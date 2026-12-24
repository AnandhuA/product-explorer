import 'package:material_ui/material_ui.dart';

import '../models/product.dart';
import '../notifiers/saved_products.dart';
import '../utils/app_sizes.dart';
import '../utils/app_strings.dart';
import '../utils/product_formatters.dart';
import '../widgets/product_widgets.dart';

Future<void> showBagSheet(
  BuildContext context, {
  required List<Product> products,
  required SavedProducts saved,
  bool catalogueLoaded = true,
}) {
  FocusScope.of(context).unfocus();
  return showModalBottomSheet<void>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    builder: (_) => BagSheet(
      products: products,
      saved: saved,
      catalogueLoaded: catalogueLoaded,
    ),
  );
}

class BagSheet extends StatelessWidget {
  const BagSheet({
    super.key,
    required this.products,
    required this.saved,
    required this.catalogueLoaded,
  });
  final List<Product> products;
  final SavedProducts saved;
  final bool catalogueLoaded;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: FractionallySizedBox(
        heightFactor: AppSizes.bagHeightFactor,
        child: ListenableBuilder(
          listenable: saved,
          builder: (context, _) {
            final items = products
                .where((product) => saved.quantity(product.id) > 0)
                .toList();
            final visibleIds = {for (final product in items) product.id};
            final unavailableIds = catalogueLoaded
                ? saved.bagProductIds.where((id) => !visibleIds.contains(id))
                : const <int>[];
            return ListView(
              padding: AppSizes.bagPadding,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        AppStrings.bag,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                    ),
                    IconButton(
                      tooltip: AppStrings.closeBag,
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                if (items.isEmpty && unavailableIds.isEmpty)
                  Padding(
                    padding: AppSizes.bagMessagePadding,
                    child: Text(
                      saved.itemCount == 0
                          ? AppStrings.emptyBag
                          : AppStrings.bagProductsUnavailable,
                    ),
                  ),
                for (final id in unavailableIds)
                  ListTile(
                    title: Text(AppStrings.unavailableProduct(id)),
                    subtitle: Text(AppStrings.bagQuantity(saved.quantity(id))),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      tooltip: AppStrings.removeUnavailableProduct(id),
                      onPressed: () =>
                          saveProductChange(context, saved.setQuantity(id, 0)),
                    ),
                  ),
                for (final product in items) ...[
                  const Divider(),
                  Row(
                    children: [
                      SizedBox.square(
                        dimension: AppSizes.bagThumbnailSize,
                        child: ProductImage(
                          url: product.thumbnail,
                          cacheWidth: AppSizes.bagThumbnailCacheWidth,
                          label: product.title,
                        ),
                      ),
                      const SizedBox(width: AppSizes.gapLarge),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              product.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              formatProductPrice(
                                product.price * saved.quantity(product.id),
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline),
                        tooltip: AppStrings.removeProduct(product.title),
                        onPressed: () => saveProductChange(
                          context,
                          saved.setQuantity(product.id, 0),
                        ),
                      ),
                    ],
                  ),
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove),
                        tooltip: AppStrings.decreaseQuantity(product.title),
                        onPressed: () => saveProductChange(
                          context,
                          saved.setQuantity(
                            product.id,
                            saved.quantity(product.id) - 1,
                          ),
                        ),
                      ),
                      Text(saved.quantity(product.id).toString()),
                      IconButton(
                        icon: const Icon(Icons.add),
                        tooltip: AppStrings.increaseQuantity(product.title),
                        onPressed: () => saveProductChange(
                          context,
                          saved.setQuantity(
                            product.id,
                            saved.quantity(product.id) + 1,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}
