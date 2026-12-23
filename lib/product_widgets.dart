import 'package:material_ui/material_ui.dart';

const imageSurface = Color(0xFFF0ECF8);
const mutedInk = Color(0xFF605873);
const purple = Color(0xFF5937B1);

class ProductImage extends StatelessWidget {
  const ProductImage({super.key, required this.url, this.label});

  final String? url;
  final String? label;

  @override
  Widget build(BuildContext context) {
    const placeholder = Center(
      child: Icon(Icons.image_not_supported_outlined, color: mutedInk),
    );
    return ColoredBox(
      color: imageSurface,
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
    final value = rating.toStringAsFixed(1);
    return Semantics(
      label: 'Rated $value out of 5',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.star_rounded, size: 18, color: Color(0xFF916000)),
          const SizedBox(width: 3),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
