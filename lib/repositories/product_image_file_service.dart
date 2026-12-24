import 'dart:typed_data';

import 'package:flutter_cache_manager/flutter_cache_manager.dart';

import '../utils/app_constants.dart';
import 'product_photos.dart';

/// Gives Cached Network Image the same Dio downloads used to populate Hive.
class ProductImageFileService extends FileService {
  ProductImageFileService(this._photos) {
    concurrentFetches = AppConstants.photoDownloadConcurrency;
  }

  final ProductPhotos _photos;

  @override
  Future<FileServiceResponse> get(
    String url, {
    Map<String, String>? headers,
  }) async => _ProductImageResponse(await _photos.load(url));
}

class _ProductImageResponse implements FileServiceResponse {
  _ProductImageResponse(this._bytes);

  final Uint8List? _bytes;

  @override
  Stream<List<int>> get content => Stream.value(_bytes ?? const <int>[]);

  @override
  int get contentLength => _bytes?.length ?? 0;

  @override
  int get statusCode => _bytes == null ? 404 : 200;

  @override
  final DateTime validTill = DateTime.now().add(const Duration(days: 7));

  @override
  String? get eTag => null;

  @override
  String get fileExtension => '.image';
}
