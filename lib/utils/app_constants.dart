abstract final class AppConstants {
  static const catalogueStorageKey = 'catalogue';
  static const appearanceKey = 'appearance';
  static const bagKey = 'bag';
  static const favouritesKey = 'favourites';
  static const bagEntrySeparator = ':';

  static const catalogueHost = 'dummyjson.com';
  static const cataloguePath = '/products';
  static const catalogueQuery = {'limit': '0'};
  static const catalogueTimeout = Duration(seconds: 15);
  static const galleryPageDuration = Duration(milliseconds: 220);
  static const catalogueShimmerDuration = Duration(milliseconds: 1400);

  static const cacheDirectory = 'product_explorer_cache';
  static const catalogueCacheBox = 'product_catalogue';
  static const catalogueCacheKey = 'snapshot_v1';
  static const photoCacheBox = 'product_photos';
  static const networkPhotoCacheKey = 'product_network_images_v1';
  static const photoDownloadConcurrency = 3;
  static const photoDownloadTimeout = Duration(seconds: 15);
  static const maxCachedPhotoBytes = 8 * 1024 * 1024;
}
