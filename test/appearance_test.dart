import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:product_explorer/main.dart';
import 'package:product_explorer/models/product.dart';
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
      await tester.runAsync(() => GoogleFonts.pendingFonts());
      await tester.pump();
      await tester.pumpAndSettle();
    }

    Brightness brightnessAt(String text) =>
        Theme.of(tester.element(find.text(text))).brightness;

    await launch();
    expect(brightnessAt('Explore'), Brightness.light);
    platform.platformBrightnessTestValue = Brightness.dark;
    await tester.pumpAndSettle();
    expect(brightnessAt('Explore'), Brightness.dark);

    await tester.tap(find.byTooltip('Switch to light mode'));
    await tester.pumpAndSettle();
    expect(brightnessAt('Explore'), Brightness.light);
    expect(prefs.getString('appearance'), 'light');

    await tester.tap(find.byTooltip('Switch to dark mode'));
    await tester.pumpAndSettle();
    expect(brightnessAt('Explore'), Brightness.dark);
    await tester.pumpWidget(const SizedBox.shrink());
    await prefs.reload();
    platform.platformBrightnessTestValue = Brightness.light;
    await launch();
    expect(brightnessAt('Explore'), Brightness.dark);

    expect(
      tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor ??
          Theme.of(tester.element(find.text('Explore')))
              .scaffoldBackgroundColor,
      Colors.black,
    );
    await tester.tap(find.text('Desk Lamp'));
    await tester.pumpAndSettle();
    expect(brightnessAt('Desk Lamp'), Brightness.dark);
    expect(
      Theme.of(tester.element(find.text('Desk Lamp'))).scaffoldBackgroundColor,
      Colors.black,
    );
    await tester.tap(find.byTooltip('Switch to light mode'));
    await tester.pumpAndSettle();
    expect(brightnessAt('Desk Lamp'), Brightness.light);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.longPress(find.byTooltip('Switch to dark mode'));
    await tester.pumpAndSettle();
    expect(prefs.getString('appearance'), 'system');
    expect(brightnessAt('Explore'), Brightness.light);
  });
}
