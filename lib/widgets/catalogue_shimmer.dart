import 'package:material_ui/material_ui.dart';

import '../utils/app_constants.dart';
import '../utils/app_sizes.dart';
import '../utils/app_strings.dart';

/// Shares one animation across all visible catalogue placeholders.
class CatalogueShimmer extends StatefulWidget {
  const CatalogueShimmer({super.key, required this.builder});

  final Widget Function(BuildContext context, Animation<double>? animation)
  builder;

  @override
  State<CatalogueShimmer> createState() => _CatalogueShimmerState();
}

class _CatalogueShimmerState extends State<CatalogueShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppConstants.catalogueShimmerDuration,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return widget.builder(
      context,
      MediaQuery.disableAnimationsOf(context) ? null : _controller,
    );
  }
}

class CatalogueSkeletonTile extends StatelessWidget {
  const CatalogueSkeletonTile({
    super.key,
    required this.animation,
    required this.announceLoading,
  });

  final Animation<double>? animation;
  final bool announceLoading;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final barHeight = MediaQuery.textScalerOf(context)
        .scale(AppSizes.catalogueSkeletonBarHeight);
    final tile = LayoutBuilder(
      builder: (context, constraints) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            height: AppSizes.tileImageHeight,
            decoration: BoxDecoration(
              color: colors.outlineVariant,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(constraints.maxWidth / 2),
                bottom: const Radius.circular(AppSizes.tileImageRadius),
              ),
            ),
          ),
          const SizedBox(height: AppSizes.gapSmall),
          _bar(colors.outlineVariant, constraints.maxWidth * .8, barHeight),
          const SizedBox(height: AppSizes.gapExtraSmall),
          _bar(colors.outlineVariant, constraints.maxWidth * .35, barHeight),
        ],
      ),
    );
    final progress = animation;
    final placeholder = progress == null
        ? tile
        : AnimatedBuilder(
            animation: progress,
            child: tile,
            builder: (context, child) {
              final position = progress.value * 4 - 2;
              return ShaderMask(
                blendMode: BlendMode.srcIn,
                shaderCallback: (bounds) => LinearGradient(
                  begin: Alignment(position - 1, -.25),
                  end: Alignment(position + 1, .25),
                  colors: [
                    colors.outlineVariant,
                    Color.lerp(colors.outlineVariant, colors.onSurface, .22)!,
                    colors.outlineVariant,
                  ],
                ).createShader(bounds),
                child: child,
              );
            },
          );

    return Semantics(
      liveRegion: announceLoading,
      label: announceLoading ? AppStrings.loadingProducts : null,
      child: placeholder,
    );
  }

  Widget _bar(Color color, double width, double height) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppSizes.gapExtraSmall),
      ),
    );
  }
}
