import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:product_explorer/main.dart';
import 'package:product_explorer/model/product.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'product_fixture.dart';

void main() {
  testWidgets('appearance follows the system and restores saved overrides', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final platform = tester.binding.platformDispatcher;
    platform.platformBrightnessTestValue = Brightness.light;
    addTearDown(platform.clearPlatformBrightnessTestValue);

    Future<void> launch() async {
      await tester.pumpWidget(
        ProductExplorer(
          loadProducts: () async => [Product.fromJson(productFixture)],
          preferences: prefs,
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> choose(String mode) async {
      await tester.tap(find.byTooltip('Appearance'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.widgetWithText(CheckedPopupMenuItem<ThemeMode>, mode),
      );
      await tester.pumpAndSettle();
    }

    Brightness brightnessAt(String text) =>
        Theme.of(tester.element(find.text(text))).brightness;

    await launch();
    expect(brightnessAt('Browse products'), Brightness.light);
    platform.platformBrightnessTestValue = Brightness.dark;
    await tester.pumpAndSettle();
    expect(brightnessAt('Browse products'), Brightness.dark);

    await choose('Light');
    expect(brightnessAt('Browse products'), Brightness.light);
    expect(prefs.getString('appearance'), 'light');

    await choose('Dark');
    expect(brightnessAt('Browse products'), Brightness.dark);
    await tester.pumpWidget(const SizedBox.shrink());
    await prefs.reload();
    platform.platformBrightnessTestValue = Brightness.light;
    await launch();
    expect(brightnessAt('Browse products'), Brightness.dark);

    await tester.tap(find.text('Desk Lamp'));
    await tester.pumpAndSettle();
    expect(brightnessAt('Product details'), Brightness.dark);
    expect(find.text('10.00% off'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await choose('System');
    expect(prefs.getString('appearance'), 'system');
    expect(brightnessAt('Browse products'), Brightness.light);
  });
}
