import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;

import 'catalogue_screen.dart';
import 'product.dart';
import 'product_repository.dart';

const canvas = Color(0xFFF8F7FB);
const ink = Color(0xFF221C3A);
const accent = Color(0xFF5937B1);

void main() {
  final repository = ProductRepository(http.Client());
  runApp(ProductExplorer(loadProducts: repository.fetchProducts));
}

class ProductExplorer extends StatelessWidget {
  const ProductExplorer({super.key, required this.loadProducts});

  final Future<List<Product>> Function() loadProducts;

  @override
  Widget build(BuildContext context) {
    final colors = ColorScheme.fromSeed(seedColor: accent);
    return MaterialApp(
      title: 'Product Explorer',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: colors,
        scaffoldBackgroundColor: canvas,
        appBarTheme: const AppBarTheme(
          backgroundColor: canvas,
          foregroundColor: ink,
          surfaceTintColor: Colors.transparent,
        ),
      ),
      home: CatalogueScreen(loadProducts: loadProducts),
    );
  }
}
