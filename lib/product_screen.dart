import 'package:material_ui/material_ui.dart';

import 'product.dart';
import 'product_widgets.dart';

class ProductScreen extends StatelessWidget {
  const ProductScreen({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Product details')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            _ProductGallery(product: product),
            const SizedBox(height: 22),
            Wrap(
              spacing: 12,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  product.displayCategory,
                  style: const TextStyle(
                    color: purple,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                ProductRating(rating: product.rating),
              ],
            ),
            const SizedBox(height: 7),
            Text(
              product.title,
              style: textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 12,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  product.displayPrice,
                  style: textTheme.headlineSmall?.copyWith(
                    color: purple,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (product.discount > 0)
                  Chip(
                    label: Text('${product.discount.toStringAsFixed(2)}% off'),
                    backgroundColor: const Color(0xFFE9E2FA),
                    side: BorderSide.none,
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              'About this product',
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              product.description,
              style: textTheme.bodyLarge?.copyWith(
                color: mutedInk,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 20),
            DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFE6E0F0)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Specifications',
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    _DetailRow(
                      label: 'Brand',
                      value: product.brand ?? 'Unspecified',
                    ),
                    _DetailRow(label: 'Stock', value: '${product.stock} units'),
                    _DetailRow(
                      label: 'Availability',
                      value: product.availability,
                    ),
                    _DetailRow(label: 'SKU', value: product.sku),
                    _DetailRow(label: 'Shipping', value: product.shipping),
                    _DetailRow(label: 'Warranty', value: product.warranty),
                    _DetailRow(label: 'Returns', value: product.returns),
                  ],
                ),
              ),
            ),
          ],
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
    if (value == null || value!.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(label, style: const TextStyle(color: mutedInk)),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: Text(
              value!,
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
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

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final images = product.images.isEmpty
        ? [product.thumbnail]
        : product.images;
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: SizedBox(
            height: 235,
            child: PageView.builder(
              controller: _controller,
              itemCount: images.length,
              onPageChanged: (page) => setState(() => _page = page),
              itemBuilder: (context, index) => ProductImage(
                url: images[index],
                label:
                    '${product.title}, image ${index + 1} of ${images.length}',
              ),
            ),
          ),
        ),
        if (images.length > 1)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                tooltip: 'Previous image',
                onPressed: _page == 0 ? null : () => _move(-1),
                icon: const Icon(Icons.chevron_left),
              ),
              Text('${_page + 1} / ${images.length}'),
              IconButton(
                tooltip: 'Next image',
                onPressed: _page == images.length - 1 ? null : () => _move(1),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
      ],
    );
  }

  void _move(int delta) {
    _controller.animateToPage(
      _page + delta,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
    );
  }
}
