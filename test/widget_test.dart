import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:product_explorer/main.dart';
import 'package:product_explorer/model/product.dart';

import 'product_fixture.dart';

void main() {
  testWidgets('loads products, opens details, and returns to catalogue', (
    tester,
  ) async {
    final pending = Completer<List<Product>>();
    await tester.pumpWidget(
      ProductExplorer(loadProducts: () => pending.future),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    pending.complete([Product.fromJson(productFixture)]);
    await tester.pumpAndSettle();
    expect(find.text('Desk Lamp'), findsOneWidget);
    expect(find.text('Home Decoration'), findsOneWidget);
    expect(find.text(r'$29.00'), findsOneWidget);
    expect(find.text('4.5'), findsOneWidget);

    await tester.tap(find.text('Desk Lamp'));
    await tester.pumpAndSettle();
    expect(find.text('Product details'), findsOneWidget);
    expect(find.text('10.00% off'), findsOneWidget);
    expect(find.text('A lamp with an adjustable shade.'), findsOneWidget);
    expect(find.text('1 / 2'), findsOneWidget);

    await tester.drag(find.byType(PageView), const Offset(-600, 0));
    await tester.pumpAndSettle();
    expect(find.text('2 / 2'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -440));
    await tester.pumpAndSettle();
    expect(find.text('Example Brand'), findsOneWidget);
    expect(find.text('14 units'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Browse products'), findsOneWidget);
  });

  testWidgets('retries after errors and empty responses', (tester) async {
    var attempts = 0;
    await tester.pumpWidget(
      ProductExplorer(
        loadProducts: () async {
          attempts++;
          if (attempts == 1) throw StateError('Connection failed');
          if (attempts == 2) return [];
          return [Product.fromJson(productFixture)];
        },
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Could not load products'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('No products available'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Desk Lamp'), findsOneWidget);
    expect(attempts, 3);
  });
}
