import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'screens/catalogue_screen.dart';
import 'model/product.dart';
import 'repository/product_repository.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final repository = ProductRepository(http.Client());
  SharedPreferences? preferences;
  try {
    preferences = await SharedPreferences.getInstance();
  } on PlatformException {
    // The app can still follow the device setting if storage is unavailable.
  }

  runApp(
    ProductExplorer(
      loadProducts: repository.fetchProducts,
      preferences: preferences,
    ),
  );
}

class ProductExplorer extends StatefulWidget {
  const ProductExplorer({
    super.key,
    required this.loadProducts,
    this.preferences,
  });

  final Future<List<Product>> Function() loadProducts;
  final SharedPreferences? preferences;

  @override
  State<ProductExplorer> createState() => _ProductExplorerState();
}

class _ProductExplorerState extends State<ProductExplorer> {
  static const _appearanceKey = 'appearance';
  late ThemeMode _mode;
  Future<bool> _pendingSave = Future.value(true);

  @override
  void initState() {
    super.initState();
    final saved = widget.preferences?.get(_appearanceKey);
    _mode = ThemeMode.values.firstWhere(
      (mode) => mode.name == saved,
      orElse: () => ThemeMode.system,
    );
  }

  Future<bool> _selectAppearance(ThemeMode mode) {
    setState(() => _mode = mode);
    // Preserve selection order even when several writes are queued.
    return _pendingSave = _pendingSave.then((_) async {
      try {
        return await widget.preferences?.setString(_appearanceKey, mode.name) ??
            false;
      } on PlatformException {
        return false;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Product Explorer',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _mode,
      home: CatalogueScreen(
        loadProducts: widget.loadProducts,
        appearance: _mode,
        onAppearanceChanged: _selectAppearance,
      ),
    );
  }
}
