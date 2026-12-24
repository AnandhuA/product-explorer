import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:product_explorer/main.dart';
import 'package:product_explorer/models/product.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'product_fixture.dart';

void main() {
  testWidgets('filters products and restores bag quantities and favourites', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({
      'bag': <String>['2:1'],
    });
    final preferences = await SharedPreferences.getInstance();
    final products = [
      Product.fromJson({...productFixture, 'brand': null}),
      Product.fromJson({
        ...productFixture,
        'id': 2,
        'title': 'Garden Chair',
        'category': 'furniture',
      }),
    ];

    Future<void> launch() async {
      await tester.pumpWidget(
        ProductExplorer(
          preferences: preferences,
          loadProducts: () async => products,
        ),
      );
      await tester.runAsync(() => GoogleFonts.pendingFonts());
      await tester.pumpAndSettle();
    }

    await launch();
    final search = find.byType(TextField);
    await tester.enterText(search, 'LAMP');
    await tester.pumpAndSettle();
    expect(find.text('Desk Lamp'), findsOneWidget);
    expect(find.text('Garden Chair'), findsNothing);
    await tester.ensureVisible(find.text('Furniture'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Furniture'));
    await tester.pumpAndSettle();
    expect(find.text('No matching products'), findsOneWidget);

    await tester.ensureVisible(find.text('All'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Desk Lamp'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Add to favourites'));
    await tester.tap(find.text('Add to bag'));
    await tester.pumpAndSettle();
    expect(find.text('Go to bag'), findsOneWidget);
    await tester.tap(find.text('Go to bag'));
    await tester.pumpAndSettle();
    expect(find.text('Garden Chair'), findsOneWidget);
    expect(find.text('1'), findsNWidgets(2));
    await tester.tap(find.byTooltip('Increase Desk Lamp quantity'));
    await tester.pumpAndSettle();
    expect(find.text('2'), findsOneWidget);
    await tester.tap(find.byTooltip('Close bag'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
    await preferences.reload();
    await launch();
    await tester.ensureVisible(find.text('Favourites'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Favourites'));
    await tester.pumpAndSettle();
    expect(find.text('Desk Lamp'), findsOneWidget);
    expect(find.text('Garden Chair'), findsNothing);

    await tester.tap(find.text('Desk Lamp'));
    await tester.pumpAndSettle();
    expect(find.text('Go to bag'), findsOneWidget);
    await tester.tap(find.text('Go to bag'));
    await tester.pumpAndSettle();
    expect(find.text(r'$58.00'), findsOneWidget);
    await tester.tap(find.byTooltip('Decrease Desk Lamp quantity'));
    await tester.pumpAndSettle();
    expect(find.text(r'$29.00'), findsWidgets);
    await tester.tap(find.byTooltip('Remove Desk Lamp'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Remove Desk Lamp'), findsNothing);
    expect(find.text('Garden Chair'), findsOneWidget);
    await tester.tap(find.byTooltip('Close bag'));
    await tester.pumpAndSettle();
    expect(find.text('Add to bag'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    final platform = tester.binding.platformDispatcher;
    platform.textScaleFactorTestValue = 2;
    addTearDown(platform.clearTextScaleFactorTestValue);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Switch to dark mode'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Desk Lamp'));
    await tester.tap(find.text('Desk Lamp'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Unspecified'),
      180,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Unspecified'), findsOneWidget);
    expect(find.text('Add to bag'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('removes a bag item that has disappeared from the catalogue', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'bag': <String>['999:3', '12:1'],
    });
    final preferences = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProductExplorer(
        preferences: preferences,
        loadProducts: () async => [Product.fromJson(productFixture)],
      ),
    );
    await tester.runAsync(() => GoogleFonts.pendingFonts());
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Bag'));
    await tester.pumpAndSettle();
    expect(find.text('Unavailable product #999'), findsOneWidget);
    expect(find.text('Desk Lamp'), findsWidgets);
    await tester.tap(find.byTooltip('Remove unavailable product #999'));
    await tester.pumpAndSettle();
    expect(find.text('Unavailable product #999'), findsNothing);
    await preferences.reload();
    expect(preferences.getStringList('bag'), ['12:1']);
  });
}
