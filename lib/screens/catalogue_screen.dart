import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/product.dart';
import '../notifiers/saved_products.dart';
import '../theme/app_theme.dart';
import '../utils/app_constants.dart';
import '../utils/app_sizes.dart';
import '../utils/app_strings.dart';
import '../widgets/appearance_button.dart';
import '../widgets/catalogue_shimmer.dart';
import '../widgets/product_widgets.dart';
import 'bag_sheet.dart';
import 'product_screen.dart';

class CatalogueScreen extends StatefulWidget {
  const CatalogueScreen({
    super.key,
    required this.loadProducts,
    required this.onAppearanceChanged,
    required this.saved,
    this.initialProducts,
  });
  final Future<List<Product>> Function() loadProducts;
  final Future<bool> Function(ThemeMode) onAppearanceChanged;
  final SavedProducts saved;
  final List<Product>? initialProducts;

  @override
  State<CatalogueScreen> createState() => _CatalogueScreenState();
}

class _CatalogueScreenState extends State<CatalogueScreen> {
  bool _loading = true;
  bool _loadFailed = false;
  List<Product>? _lastCatalogue;
  int _request = 0;
  final _searchController = TextEditingController();
  String _query = '';
  String? _category;
  bool _favourites = false;

  @override
  void initState() {
    super.initState();
    _lastCatalogue = widget.initialProducts;
    unawaited(_load());
  }

  @override
  void didUpdateWidget(CatalogueScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.loadProducts != widget.loadProducts) {
      _loading = true;
      _loadFailed = false;
      unawaited(_load());
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _query = '';
      _category = null;
      _favourites = false;
    });
  }

  Future<void> _load() async {
    final request = ++_request;
    try {
      final products = await widget.loadProducts();
      if (!mounted || request != _request) return;
      setState(() {
        _lastCatalogue = products;
        _loading = false;
        _loadFailed = false;
      });
    } catch (_) {
      if (!mounted || request != _request) return;
      setState(() {
        _loading = false;
        _loadFailed = true;
      });
    }
  }

  Future<void> _refresh() async {
    if (_loading) return;
    setState(() {
      _loading = true;
      _loadFailed = false;
    });
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: _favourites
            ? ListenableBuilder(
                listenable: widget.saved,
                builder: (context, _) => _browse(),
              )
            : _browse(),
      ),
    );
  }

  Widget _browse() {
    final catalogue = _lastCatalogue;
    final products = catalogue ?? const <Product>[];
    final showLoading = _loading && products.isEmpty;
    final categories = {
      for (final product in products) product.category: product.displayCategory,
    };
    final matches = products.asMap().entries.where((entry) {
      final product = entry.value;
      return (_category == null || product.category == _category) &&
          (!_favourites || widget.saved.isFavourite(product.id)) &&
          product.title.toLowerCase().contains(_query);
    }).toList();

    return RefreshIndicator(
      onRefresh: _refresh,
      child: CustomScrollView(
        key: const PageStorageKey(AppConstants.catalogueStorageKey),
        physics: const AlwaysScrollableScrollPhysics(),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          _header(products, catalogueLoaded: catalogue != null),
          if (catalogue != null && !showLoading && (_loading || _loadFailed))
            _savedCatalogueStatus(refreshing: _loading),
          if (showLoading)
            SliverPadding(
              padding: const EdgeInsets.only(top: AppSizes.pageInset),
              sliver: CatalogueShimmer(
                builder: (context, animation) => _grid(
                  itemCount: AppSizes.catalogueSkeletonCount,
                  itemBuilder: (context, index) => CatalogueSkeletonTile(
                    animation: animation,
                    announceLoading: index == 0,
                  ),
                ),
              ),
            )
          else if (_loadFailed && catalogue == null)
            _message(
              AppStrings.couldNotLoadProducts,
              AppStrings.connectionRetry,
              onAction: _refresh,
            )
          else if (products.isEmpty)
            _message(
              AppStrings.noProducts,
              AppStrings.checkForNewProducts,
              onAction: _loading || _loadFailed ? null : _refresh,
            )
          else ...[
            _searchField(),
            _filters(categories),
            if (matches.isEmpty)
              _message(
                AppStrings.noMatches,
                AppStrings.adjustSearch,
                onAction: _clearFilters,
                actionLabel: AppStrings.clearFilters,
              )
            else
              _productGrid(matches, products),
          ],
        ],
      ),
    );
  }

  Widget _savedCatalogueStatus({required bool refreshing}) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: AppSizes.browseSearchPadding,
        child: Row(
          children: [
            Expanded(
              child: Semantics(
                liveRegion: true,
                child: Text(
                  refreshing
                      ? AppStrings.refreshingSavedCatalogue
                      : AppStrings.showingSavedCatalogue,
                ),
              ),
            ),
            if (!refreshing)
              TextButton(
                onPressed: _refresh,
                child: const Text(AppStrings.retry),
              ),
          ],
        ),
      ),
    );
  }

  Widget _header(List<Product> products, {required bool catalogueLoaded}) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return SliverPadding(
      padding: AppSizes.browseHeaderPadding,
      sliver: SliverToBoxAdapter(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppStrings.explore,
                    style: theme.textTheme.headlineLarge?.copyWith(
                      fontSize: AppSizes.exploreTitle,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (catalogueLoaded)
                    Text(
                      AppStrings.productCount(products.length),
                      style: TextStyle(color: colors.onSurfaceVariant),
                    ),
                ],
              ),
            ),
            AppearanceButton(onChanged: widget.onAppearanceChanged),
            const SizedBox(width: AppSizes.gapMedium),
            ListenableBuilder(
              listenable: widget.saved,
              child: RoundAction(
                icon: Icons.shopping_bag_outlined,
                tooltip: AppStrings.bag,
                onPressed: () => showBagSheet(
                  context,
                  products: products,
                  saved: widget.saved,
                  catalogueLoaded: catalogueLoaded,
                ),
              ),
              builder: (context, child) {
                final count = widget.saved.itemCount;
                return Badge.count(
                  count: count,
                  isLabelVisible: count > 0,
                  backgroundColor: colors.primary,
                  textColor: colors.onPrimary,
                  child: child,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _searchField() {
    final colors = Theme.of(context).colorScheme;
    return SliverPadding(
      padding: AppSizes.browseSearchPadding,
      sliver: SliverToBoxAdapter(
        child: TextField(
          controller: _searchController,
          onChanged: (value) {
            final query = value.trim().toLowerCase();
            if (query != _query) setState(() => _query = query);
          },
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: AppStrings.searchProducts,
            hintStyle: TextStyle(color: colors.onSurfaceVariant),
            prefixIcon: Icon(Icons.search, color: colors.onSurfaceVariant),
            filled: true,
            fillColor: colors.surfaceContainerLowest,
            constraints: const BoxConstraints(minHeight: AppSizes.searchHeight),
            contentPadding: AppSizes.searchPadding,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSizes.searchRadius),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSizes.searchRadius),
              borderSide: BorderSide(color: colors.outline),
            ),
          ),
        ),
      ),
    );
  }

  Widget _filters(Map<String, String> categories) {
    return SliverPadding(
      padding: AppSizes.browseFiltersPadding,
      sliver: SliverToBoxAdapter(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _chip(
                AppStrings.all,
                _category == null,
                () => setState(() => _category = null),
              ),
              for (final entry in categories.entries)
                _chip(
                  entry.value,
                  _category == entry.key,
                  () => setState(() => _category = entry.key),
                ),
              _chip(
                AppStrings.favourites,
                _favourites,
                () => setState(() => _favourites = !_favourites),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _productGrid(
    List<MapEntry<int, Product>> matches,
    List<Product> products,
  ) {
    return _grid(
      itemCount: matches.length,
      itemBuilder: (context, index) {
        final entry = matches[index];
        final product = entry.value;
        return _ProductTile(
          product: product,
          tint: AppTheme.tint(context, entry.key),
          open: () {
            FocusScope.of(context).unfocus();
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => ProductScreen(
                  product: product,
                  tintIndex: entry.key,
                  saved: widget.saved,
                  onAppearanceChanged: widget.onAppearanceChanged,
                  onOpenBag: (context) => showBagSheet(
                    context,
                    products: products,
                    saved: widget.saved,
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _grid({
    required int itemCount,
    required IndexedWidgetBuilder itemBuilder,
  }) {
    final scaler = MediaQuery.textScalerOf(context);
    return SliverPadding(
      padding: AppSizes.browseGridPadding,
      sliver: SliverLayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.crossAxisExtent;
          final gap = AppSizes.gridColumnGap;
          final minWidth = math.max(
            AppSizes.gridMinTileWidth,
            scaler.scale(AppSizes.tileInlineMetadataWidth),
          );
          final maxColumns = switch (width) {
            >= AppSizes.gridFourColumnWidth => 4,
            >= AppSizes.gridThreeColumnWidth => 3,
            _ => 2,
          };
          final columns = ((width + gap) ~/ (minWidth + gap)).clamp(
            1,
            maxColumns,
          );
          final tileWidth = (width - (columns - 1) * gap) / columns;
          final metadataHeight =
              scaler.scale(AppSizes.tilePriceSize) *
                  AppSizes.tileMetadataLineHeight +
              (tileWidth < scaler.scale(AppSizes.tileInlineMetadataWidth)
                  ? scaler.scale(AppSizes.ratingTextSize) *
                        AppSizes.tileMetadataLineHeight
                  : 0);
          return SliverGrid.builder(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              crossAxisSpacing: AppSizes.gridColumnGap,
              mainAxisSpacing: AppSizes.gridRowGap,
              mainAxisExtent:
                  AppSizes.tileImageHeight +
                  AppSizes.gapSmall +
                  AppSizes.gapExtraSmall +
                  scaler.scale(AppSizes.tileTitleSize) *
                      AppSizes.tileTitleLines *
                      AppSizes.tileTitleLineHeight +
                  metadataHeight,
            ),
            itemCount: itemCount,
            itemBuilder: itemBuilder,
          );
        },
      ),
    );
  }

  Widget _chip(String label, bool selected, VoidCallback tap) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(right: AppSizes.gapMedium),
      child: Semantics(
        selected: selected,
        child: TextButton(
          onPressed: tap,
          style: TextButton.styleFrom(
            minimumSize: const Size(0, AppSizes.filterHeight),
            padding: AppSizes.filterPadding,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            backgroundColor: selected
                ? colors.onSurface
                : colors.surfaceContainerLowest,
            foregroundColor: selected ? colors.surface : colors.onSurface,
            textStyle: const TextStyle(fontSize: AppSizes.filterText),
          ),
          child: Text(label),
        ),
      ),
    );
  }

  Widget _message(
    String title,
    String message, {
    VoidCallback? onAction,
    String actionLabel = AppStrings.retry,
  }) {
    return SliverFillRemaining(
      hasScrollBody: false,
      child: Center(
        child: Padding(
          padding: AppSizes.catalogueMessagePadding,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AppSizes.gapSmall),
              Text(message, textAlign: TextAlign.center),
              if (onAction != null) ...[
                const SizedBox(height: AppSizes.gapExtraLarge),
                FilledButton(onPressed: onAction, child: Text(actionLabel)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ProductTile extends StatelessWidget {
  const _ProductTile({
    required this.product,
    required this.tint,
    required this.open,
  });
  final Product product;
  final Color tint;
  final VoidCallback open;

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    return InkWell(
      onTap: open,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final radius = Radius.circular(constraints.maxWidth / 2);
              return ClipRRect(
                borderRadius: BorderRadius.vertical(
                  top: radius,
                  bottom: const Radius.circular(AppSizes.tileImageRadius),
                ),
                child: ColoredBox(
                  color: tint,
                  child: SizedBox(
                    height: AppSizes.tileImageHeight,
                    width: double.infinity,
                    child: Padding(
                      padding: AppSizes.tileImagePadding,
                      child: ProductImageHero(
                        productId: product.id,
                        image: ProductImage(
                          url: product.thumbnail,
                          cacheWidth: AppSizes.tileImageCacheWidth,
                          label: product.title,
                          shadow: true,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: AppSizes.gapSmall),
          SizedBox(
            height:
                scaler.scale(AppSizes.tileTitleSize) *
                AppSizes.tileTitleLines *
                AppSizes.tileTitleLineHeight,
            child: Text(
              product.title,
              maxLines: AppSizes.tileTitleLines,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: AppSizes.tileTitleSize,
                height: AppSizes.tileTitleLineHeight,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: AppSizes.gapExtraSmall),
          LayoutBuilder(
            builder: (context, constraints) {
              final price = Text(
                product.displayPrice,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: AppSizes.tilePriceSize,
                  fontWeight: FontWeight.w800,
                ),
              );
              final rating = ProductRating(rating: product.rating);
              if (constraints.maxWidth <
                  scaler.scale(AppSizes.tileInlineMetadataWidth)) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    price,
                    Align(alignment: Alignment.centerRight, child: rating),
                  ],
                );
              }
              return Row(
                children: [
                  Expanded(child: price),
                  const SizedBox(width: AppSizes.gapExtraSmall),
                  rating,
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
