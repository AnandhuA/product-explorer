import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models/product.dart';
import 'notifiers/saved_products.dart';
import 'repositories/offline_catalogue_cache.dart';
import 'repositories/preferences_repository.dart';
import 'repositories/product_image_file_service.dart';
import 'repositories/product_photos.dart';
import 'repositories/product_repository.dart';
import 'screens/catalogue_screen.dart';
import 'theme/app_theme.dart';
import 'utils/app_constants.dart';
import 'utils/app_strings.dart';
import 'widgets/cached_product_photo.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await PreferencesRepository.open();
  OfflineCatalogueCache? cache;
  try {
    await Hive.initFlutter(AppConstants.cacheDirectory);
    cache = await OfflineCatalogueCache.open();
  } on HiveError {
    // The app can still browse online if its local cache cannot be opened.
  } on Exception {
    // Local storage can be unavailable, for example in a private browser.
  }
  runApp(ProductExplorer(preferences: preferences, cache: cache));
}

class ProductExplorer extends StatefulWidget {
  const ProductExplorer({
    super.key,
    this.loadProducts,
    this.preferences,
    this.cache,
    this.dio,
  });

  final Future<List<Product>> Function()? loadProducts;
  final SharedPreferences? preferences;
  final OfflineCatalogueCache? cache;
  final Dio? dio;

  @override
  State<ProductExplorer> createState() => _ProductExplorerState();
}

class _ProductExplorerState extends State<ProductExplorer> {
  late final Dio _client = widget.dio ?? Dio();
  CacheManager? _imageCache;
  late final ProductPhotos? _photos;
  late final List<Product>? _initialProducts;
  int _request = 0;
  late final PreferencesRepository _preferences;
  late final SavedProducts _saved;
  late ThemeMode _mode;

  @override
  void initState() {
    super.initState();
    _preferences = PreferencesRepository(widget.preferences);
    _saved = SavedProducts(_preferences);
    final cache = widget.cache;
    final photos = cache == null ? null : ProductPhotos(cache, _client);
    _photos = photos;
    _initialProducts = cache?.readCatalogue();
    final savedMode = _preferences.readString(AppConstants.appearanceKey);
    _mode = ThemeMode.values.firstWhere(
      (mode) => mode.name == savedMode,
      orElse: () => ThemeMode.system,
    );
  }

  CacheManager _networkImageCache(ProductPhotos photos) =>
      _imageCache ??= CacheManager(
        Config(
          AppConstants.networkPhotoCacheKey,
          fileService: ProductImageFileService(photos),
        ),
      );

  Future<List<Product>> _fetchProducts() async {
    final request = ++_request;
    final load =
        widget.loadProducts ?? ProductRepository(_client).fetchProducts;
    final products = await load();
    final cache = widget.cache;
    if (cache != null && mounted && request == _request) {
      try {
        await cache.saveCatalogue(products);
      } on HiveError {
        // A storage failure should not prevent browsing the live catalogue.
      } on Exception {
        // Keep serving the live response when the device cannot save it.
      }
      if (mounted && request == _request) {
        unawaited(_photos?.warmCatalogue(products));
      }
    }
    return products;
  }

  Future<bool> _selectAppearance(ThemeMode mode) {
    setState(() => _mode = mode);
    return _preferences.writeString(AppConstants.appearanceKey, mode.name);
  }

  @override
  void dispose() {
    _photos?.dispose();
    unawaited(_imageCache?.dispose());
    if (widget.dio == null) _client.close(force: true);
    unawaited(widget.cache?.close());
    _saved.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = MaterialApp(
      title: AppStrings.appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _mode,
      home: CatalogueScreen(
        loadProducts: widget.cache == null
            ? widget.loadProducts ?? _fetchProducts
            : _fetchProducts,
        initialProducts: _initialProducts,
        saved: _saved,
        onAppearanceChanged: _selectAppearance,
      ),
    );
    final photos = _photos;
    return photos == null
        ? app
        : ProductPhotoScope(
            photos: photos,
            createImageCache: kIsWeb ? null : () => _networkImageCache(photos),
            child: app,
          );
  }
}
