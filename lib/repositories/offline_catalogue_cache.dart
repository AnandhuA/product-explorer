import 'dart:convert';
import 'dart:typed_data';

import 'package:hive/hive.dart';

import '../models/product.dart';
import '../utils/app_constants.dart';
import 'product_repository.dart';

/// Stores one complete catalogue and reads photo bytes on demand.
class OfflineCatalogueCache {
  OfflineCatalogueCache._(this._catalogue, this._photos);

  final Box<String> _catalogue;
  final LazyBox<Uint8List> _photos;

  static Future<OfflineCatalogueCache> open() async {
    final catalogue = await Hive.openBox<String>(
      AppConstants.catalogueCacheBox,
    );
    try {
      final photos = await Hive.openLazyBox<Uint8List>(
        AppConstants.photoCacheBox,
      );
      return OfflineCatalogueCache._(catalogue, photos);
    } catch (_) {
      await catalogue.close();
      rethrow;
    }
  }

  List<Product>? readCatalogue() {
    if (!_catalogue.isOpen) return null;
    final snapshot = _catalogue.get(AppConstants.catalogueCacheKey);
    if (snapshot == null) return null;
    try {
      return ProductRepository.decodeCatalogue(snapshot);
    } on FormatException {
      return null;
    }
  }

  Future<void> saveCatalogue(List<Product> products) => _catalogue.put(
    AppConstants.catalogueCacheKey,
    jsonEncode({
      'savedAt': DateTime.now().toUtc().toIso8601String(),
      'products': [for (final product in products) product.toJson()],
    }),
  );

  Future<Uint8List?> readPhoto(String url) => _photos.get(url);

  Future<void> savePhoto(String url, Uint8List bytes) =>
      _photos.put(url, bytes);

  Future<void> close() async {
    await Future.wait([_catalogue.close(), _photos.close()]);
  }
}
