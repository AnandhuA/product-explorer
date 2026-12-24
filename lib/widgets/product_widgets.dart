import 'dart:ui' show ImageFilter;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/colors.dart';
import '../utils/app_sizes.dart';
import '../utils/app_strings.dart';
import '../utils/product_formatters.dart';
import 'cached_product_photo.dart';

Future<void> saveProductChange(
  BuildContext context,
  Future<bool> result, {
  String? success,
}) async {
  final saved = await result;
  final message = saved ? success : AppStrings.couldNotSaveChanges;
  if (!context.mounted || message == null) return;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

class ProductImageHero extends StatelessWidget {
  const ProductImageHero({
    super.key,
    required this.productId,
    required this.image,
    this.active = true,
  });

  final int productId;
  final ProductImage image;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return HeroMode(
      enabled: active && !MediaQuery.disableAnimationsOf(context),
      child: Hero(
        tag: (ProductImageHero, productId),
        flightShuttleBuilder: (_, _, _, source, _) =>
            (source.widget as Hero).child,
        child: image,
      ),
    );
  }
}

class ProductImage extends StatelessWidget {
  const ProductImage({
    super.key,
    required this.url,
    this.label,
    this.shadow = false,
    this.cacheWidth,
  });
  final String? url;
  final String? label;
  final bool shadow;
  final int? cacheWidth;

  @override
  Widget build(BuildContext context) {
    final placeholder = Center(
      child: Icon(
        Icons.image_not_supported_outlined,
        semanticLabel: AppStrings.imageUnavailable,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
    final source = url?.trim();
    if (source == null || source.isEmpty) return placeholder;
    Widget frameBuilder(
      BuildContext context,
      Widget child,
      int? frame,
      bool synchronous,
    ) {
      if (!shadow || frame == null) return child;
      return Stack(
        fit: StackFit.expand,
        children: [
          ExcludeSemantics(
            child: Transform.translate(
              offset: AppSizes.imageShadowOffset,
              child: ImageFiltered(
                imageFilter: ImageFilter.blur(
                  sigmaX: AppSizes.imageShadowBlur,
                  sigmaY: AppSizes.imageShadowBlur,
                ),
                child: ColorFiltered(
                  colorFilter: const ColorFilter.mode(
                    AppColors.imageShadow,
                    BlendMode.srcIn,
                  ),
                  child: child,
                ),
              ),
            ),
          ),
          child,
        ],
      );
    }

    final scope = ProductPhotoScope.maybeOf(context);
    Widget networkImage(BuildContext context) => Image(
      image: ResizeImage.resizeIfNeeded(
        cacheWidth,
        null,
        CachedNetworkImageProvider(
          source,
          cacheManager: scope?.createImageCache?.call(),
        ),
      ),
      fit: BoxFit.contain,
      semanticLabel: label,
      errorBuilder: (_, _, _) => placeholder,
      frameBuilder: frameBuilder,
    );

    if (scope != null) {
      return CachedProductPhoto(
        source: source,
        photos: scope.photos,
        networkFallback: networkImage,
        placeholder: placeholder,
        frameBuilder: frameBuilder,
        label: label,
        cacheWidth: cacheWidth,
      );
    }
    return networkImage(context);
  }
}

class ProductRating extends StatelessWidget {
  const ProductRating({
    super.key,
    required this.rating,
    this.showScale = false,
  });
  final double rating;
  final bool showScale;

  @override
  Widget build(BuildContext context) {
    final value = formatProductRating(rating);
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Semantics(
      label: AppStrings.rated(value),
      excludeSemantics: true,
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSizes.ratingGap,
        children: [
          Icon(Icons.star_rounded, size: AppSizes.ratingIconSize, color: muted),
          Text(
            showScale ? AppStrings.ratingOutOfFive(value) : value,
            style: TextStyle(color: muted, fontSize: AppSizes.ratingTextSize),
          ),
        ],
      ),
    );
  }
}
