import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:hive/hive.dart';

import '../models/product.dart';
import '../utils/app_constants.dart';
import 'offline_catalogue_cache.dart';

/// Shares ongoing downloads between the UI and the background queue.
class ProductPhotos {
  ProductPhotos(this._cache, this._client);

  final OfflineCatalogueCache _cache;
  final Dio _client;
  final _inFlight = <String, Future<Uint8List?>>{};
  final _savedPhotos = StreamController<String>.broadcast();
  final _activeAborts = <CancelToken>{};

  Stream<String> get savedPhotos => _savedPhotos.stream;

  bool _disposed = false;
  int _generation = 0;

  Future<Uint8List?> load(String source) {
    if (_disposed) return Future.value(null);
    final uri = Uri.tryParse(source.trim());
    if (uri == null ||
        !uri.hasAuthority ||
        (uri.scheme != 'https' && uri.scheme != 'http')) {
      return Future.value(null);
    }
    final key = uri.toString();
    return _inFlight.putIfAbsent(
      key,
      () => _readOrDownload(uri, key).whenComplete(() {
        _inFlight.remove(key);
      }),
    );
  }

  Future<void> warmCatalogue(List<Product> products) async {
    final generation = ++_generation;
    final urls = {
      for (final product in products)
        if (product.thumbnail case final String url) url.trim(),
      for (final product in products) ...product.images,
    };
    final queue = urls.iterator;
    Future<void> worker() async {
      while (!_disposed && generation == _generation && queue.moveNext()) {
        await load(queue.current);
      }
    }

    await Future.wait(
      List.generate(AppConstants.photoDownloadConcurrency, (_) => worker()),
    );
  }

  Future<Uint8List?> readCached(String source) async {
    if (_disposed) return null;
    final key = Uri.tryParse(source.trim())?.toString();
    if (key == null) return null;
    try {
      final saved = await _cache.readPhoto(key);
      return saved == null || saved.isEmpty ? null : saved;
    } on HiveError {
      return null;
    } on Exception {
      return null;
    }
  }

  Future<Uint8List?> _readOrDownload(Uri uri, String key) async {
    final saved = await readCached(key);
    if (saved != null) return saved;
    if (_disposed) return null;

    final abort = CancelToken();
    _activeAborts.add(abort);
    final timer = Timer(AppConstants.photoDownloadTimeout, () {
      abort.cancel('Photo request timed out');
    });
    try {
      final response = await _client.getUri<ResponseBody>(
        uri,
        cancelToken: abort,
        options: Options(
          responseType: ResponseType.stream,
          validateStatus: (_) => true,
        ),
      );
      final body = response.data;
      if (body == null) return null;
      final type = response.headers.value(Headers.contentTypeHeader);
      final length = int.tryParse(
        response.headers.value(Headers.contentLengthHeader) ?? '',
      );
      if (response.statusCode != 200 ||
          (length ?? 0) > AppConstants.maxCachedPhotoBytes ||
          (type != null &&
              !type.startsWith('image/') &&
              !type.startsWith('application/octet-stream'))) {
        await body.stream.listen(null).cancel();
        return null;
      }

      final buffer = BytesBuilder(copy: false);
      await for (final chunk in body.stream.timeout(
        AppConstants.photoDownloadTimeout,
      )) {
        if (_disposed ||
            buffer.length + chunk.length > AppConstants.maxCachedPhotoBytes) {
          return null;
        }
        buffer.add(chunk);
      }
      final bytes = buffer.takeBytes();
      if (bytes.isEmpty || _disposed) return null;
      try {
        await _cache.savePhoto(key, bytes);
        if (!_disposed) _savedPhotos.add(key);
      } on HiveError {
        // Display the downloaded photo even if persistence is unavailable.
      } on Exception {
        // A quota or storage failure should not break online viewing.
      }
      return bytes;
    } on Exception {
      return null;
    } finally {
      timer.cancel();
      _activeAborts.remove(abort);
      if (!abort.isCancelled) abort.cancel('Photo request ended');
    }
  }

  void dispose() {
    _disposed = true;
    for (final abort in _activeAborts) {
      if (!abort.isCancelled) abort.cancel('Photo request ended');
    }
    unawaited(_savedPhotos.close());
  }
}
