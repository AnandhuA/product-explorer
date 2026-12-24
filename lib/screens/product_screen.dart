import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/product.dart';
import '../notifiers/saved_products.dart';
import '../theme/app_theme.dart';
import '../utils/app_constants.dart';
import '../utils/app_sizes.dart';
import '../utils/app_strings.dart';
import '../utils/product_formatters.dart';
import '../widgets/appearance_button.dart';
import '../widgets/product_widgets.dart';

class ProductScreen extends StatelessWidget {
  const ProductScreen({
    super.key,
    required this.product,
    required this.tintIndex,
    required this.saved,
    required this.onAppearanceChanged,
    required this.onOpenBag,
  });

  final Product product;
  final int tintIndex;
  final SavedProducts saved;
  final Future<bool> Function(ThemeMode) onAppearanceChanged;
  final Future<void> Function(BuildContext) onOpenBag;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                final radius = Radius.circular(
                  math.min(AppSizes.detailHeroRadius, constraints.maxWidth / 2),
                );
                return ClipRRect(
                  borderRadius: BorderRadius.vertical(bottom: radius),
                  child: ColoredBox(
                    color: AppTheme.tint(context, tintIndex),
                    child: SizedBox(
                      height: AppSizes.detailHeroHeight,
                      child: Stack(
                        children: [
                          Positioned.fill(
                            top: AppSizes.detailGalleryTopInset,
                            bottom: AppSizes.detailGalleryBottomInset,
                            left: AppSizes.pageInset,
                            right: AppSizes.pageInset,
                            child: _ProductGallery(product: product),
                          ),
                          Positioned(
                            top: AppSizes.pageInset,
                            left: AppSizes.pageInset,
                            child: RoundAction(
                              tooltip: AppStrings.back,
                              icon: Icons.arrow_back,
                              onPressed: () => Navigator.of(context).maybePop(),
                            ),
                          ),
                          Positioned(
                            top: AppSizes.pageInset,
                            right: AppSizes.pageInset,
                            child: AppearanceButton(
                              onChanged: onAppearanceChanged,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
            Padding(
              padding: AppSizes.detailContentPadding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          product.displayCategory,
                          style: TextStyle(
                            color: colors.primary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSizes.gapLarge),
                      Flexible(
                        child: ProductRating(
                          rating: product.rating,
                          showScale: true,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSizes.detailTitleSpacing),
                  Text(
                    product.title,
                    style: theme.textTheme.headlineLarge?.copyWith(
                      fontSize: AppSizes.detailTitleSize,
                      height: AppSizes.detailTitleLineHeight,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: AppSizes.detailPriceSpacing),
                  Wrap(
                    spacing: AppSizes.gapLarge,
                    runSpacing: AppSizes.gapSmall,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        product.displayPrice,
                        style: const TextStyle(
                          fontSize: AppSizes.detailPriceSize,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (product.discount > 0)
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: AppTheme.tint(context),
                            borderRadius: BorderRadius.circular(
                              AppSizes.discountRadius,
                            ),
                          ),
                          child: Padding(
                            padding: AppSizes.discountPadding,
                            child: Text(
                              formatProductDiscount(product.discount),
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSizes.gapExtraLarge),
                  Text(
                    product.description,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: colors.onSurfaceVariant,
                      height: AppSizes.descriptionLineHeight,
                    ),
                  ),
                  const SizedBox(height: AppSizes.specificationsSpacing),
                  Text(
                    AppStrings.specifications,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontSize: AppSizes.specificationsTitleSize,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: AppSizes.gapLarge),
                  _DetailRow(label: AppStrings.brand, value: product.brand),
                  _DetailRow(
                    label: AppStrings.stock,
                    value: AppStrings.stockUnits(product.stock),
                  ),
                  _DetailRow(
                    label: AppStrings.availability,
                    value: product.availability,
                  ),
                  _DetailRow(label: AppStrings.sku, value: product.sku),
                  _DetailRow(
                    label: AppStrings.shipping,
                    value: product.shipping,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: colors.outline)),
        ),
        child: SafeArea(
          top: false,
          minimum: AppSizes.detailActionsPadding,
          child: ListenableBuilder(
            listenable: saved,
            builder: (context, _) {
              final favourite = saved.isFavourite(product.id);
              final inBag = saved.quantity(product.id) > 0;
              return Row(
                children: [
                  RoundAction(
                    icon: favourite ? Icons.favorite : Icons.favorite_border,
                    selected: favourite,
                    tooltip: favourite
                        ? AppStrings.removeFavourite
                        : AppStrings.addFavourite,
                    onPressed: () => saveProductChange(
                      context,
                      saved.toggleFavourite(product.id),
                    ),
                  ),
                  const SizedBox(width: AppSizes.gapLarge),
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, AppSizes.addToBagHeight),
                        padding: AppSizes.addToBagPadding,
                      ),
                      onPressed: () {
                        if (saved.quantity(product.id) > 0) {
                          onOpenBag(context);
                        } else {
                          saveProductChange(
                            context,
                            saved.setQuantity(product.id, 1),
                            success: AppStrings.addedToBag,
                          );
                        }
                      },
                      child: Text(
                        inBag ? AppStrings.goToBag : AppStrings.addToBag,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});
  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final display = value?.trim();
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: colors.outline)),
      ),
      child: Padding(
        padding: AppSizes.specificationRowPadding,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(color: colors.onSurfaceVariant),
              ),
            ),
            const SizedBox(width: AppSizes.gapLarge),
            Expanded(
              flex: 2,
              child: Text(
                display == null || display.isEmpty
                    ? AppStrings.unspecified
                    : display,
                textAlign: TextAlign.end,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProductGallery extends StatefulWidget {
  const _ProductGallery({required this.product});
  final Product product;

  @override
  State<_ProductGallery> createState() => _ProductGalleryState();
}

class _ProductGalleryState extends State<_ProductGallery> {
  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _move(int delta) {
    if (!_controller.hasClients) return;
    final target = _page + delta;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.jumpToPage(target);
      return;
    }
    _controller.animateToPage(
      target,
      duration: AppConstants.galleryPageDuration,
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final sources = product.images.isEmpty
        ? [product.thumbnail]
        : product.images;
    return Column(
      children: [
        Expanded(
          child: PageView.builder(
            controller: _controller,
            itemCount: sources.length,
            onPageChanged: (page) => setState(() => _page = page),
            itemBuilder: (context, index) => ProductImageHero(
              productId: product.id,
              active: _page == index,
              image: ProductImage(
                url: sources[index],
                shadow: true,
                label: AppStrings.productImage(
                  product.title,
                  index + 1,
                  sources.length,
                ),
              ),
            ),
          ),
        ),
        if (sources.length > 1)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                tooltip: AppStrings.previousImage,
                onPressed: _page == 0 ? null : () => _move(-1),
                icon: const Icon(Icons.chevron_left),
              ),
              Flexible(
                child: Text(
                  AppStrings.imagePosition(_page + 1, sources.length),
                  textAlign: TextAlign.center,
                ),
              ),
              IconButton(
                tooltip: AppStrings.nextImage,
                onPressed: _page == sources.length - 1 ? null : () => _move(1),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
      ],
    );
  }
}
