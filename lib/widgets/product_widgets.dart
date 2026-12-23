import 'package:material_ui/material_ui.dart';

import '../utils/product_formatters.dart';

class ProductImage extends StatelessWidget {
  const ProductImage({super.key, required this.url, this.label});

  final String? url;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final placeholder = Center(
      child: Icon(
        Icons.image_not_supported_outlined,
        color: colors.onSurfaceVariant,
      ),
    );
    return ColoredBox(
      color: colors.surfaceContainerHighest,
      child: url == null || url!.isEmpty
          ? placeholder
          : Image.network(
              url!,
              fit: BoxFit.contain,
              semanticLabel: label,
              errorBuilder: (_, _, _) => placeholder,
            ),
    );
  }
}

class ProductRating extends StatelessWidget {
  const ProductRating({super.key, required this.rating});

  final double rating;

  @override
  Widget build(BuildContext context) {
    final value = formatProductRating(rating);
    return Semantics(
      label: 'Rated $value out of 5',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.star_rounded,
            size: 18,
            color: Theme.of(context).colorScheme.tertiary,
          ),
          const SizedBox(width: 3),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
