import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:product_explorer/main.dart';
import 'package:product_explorer/models/product.dart';
import 'package:product_explorer/widgets/catalogue_shimmer.dart';
import 'package:product_explorer/widgets/product_widgets.dart';

import 'product_fixture.dart';

void main() {
  testWidgets('loads products, opens details, and returns to catalogue', (
    tester,
  ) async {
    final pending = Completer<List<Product>>();
    await tester.pumpWidget(
      ProductExplorer(loadProducts: () => pending.future),
    );
    await tester.runAsync(() => GoogleFonts.pendingFonts());
    await tester.pump();
    expect(find.byType(CatalogueSkeletonTile), findsWidgets);
    expect(find.byType(ShaderMask), findsWidgets);
    expect(find.bySemanticsLabel('Loading products'), findsOneWidget);

    pending.complete([
      Product.fromJson({
        ...productFixture,
        'id': 13,
        'title': 'Garden Chair',
        'price': 45,
        'rating': 4,
      }),
      Product.fromJson(productFixture),
    ]);
    await tester.pumpAndSettle();
    expect(find.text('Desk Lamp'), findsOneWidget);
    expect(find.text('Home Decoration'), findsOneWidget);
    expect(find.text(r'$29.00'), findsOneWidget);
    expect(find.text('4.5'), findsOneWidget);

    expect(
      tester
          .widgetList<Hero>(find.byType(Hero))
          .map((hero) => hero.tag)
          .toSet(),
      hasLength(2),
    );
    await tester.enterText(find.byType(TextField), 'lamp');
    await tester.pumpAndSettle();
    expect(find.text('Garden Chair'), findsNothing);

    Finder imageWithLabel(String label) => find.byWidgetPredicate(
      (widget) => widget is ProductImage && widget.label == label,
    );

    Color backgroundOf(Finder image) => tester
        .widget<ColoredBox>(
          find.ancestor(of: image, matching: find.byType(ColoredBox)).first,
        )
        .color;

    final tileImage = imageWithLabel('Desk Lamp');
    final lightTint = backgroundOf(tileImage);
    final firstGalleryImage = imageWithLabel('Desk Lamp, image 1 of 2');
    final tileBounds = tester.getRect(tileImage);
    await tester.tap(find.text('Desk Lamp'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(tileImage, findsOneWidget);
    expect(tester.getRect(tileImage), isNot(tileBounds));
    expect(
      find.ancestor(of: tileImage, matching: find.byType(Hero)),
      findsNothing,
    );
    await tester.pumpAndSettle();
    expect(find.byTooltip('Back'), findsOneWidget);

    expect(find.text('1 / 2'), findsOneWidget);
    expect(backgroundOf(firstGalleryImage), lightTint);

    await tester.drag(find.byType(PageView), const Offset(-600, 0));
    await tester.pumpAndSettle();
    expect(find.text('2 / 2'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Example Brand'),
      220,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Example Brand'), findsOneWidget);
    expect(find.text('10.00% off'), findsOneWidget);
    expect(find.text('A lamp with an adjustable shade.'), findsOneWidget);
    expect(find.text('14 units'), findsOneWidget);

    await tester.ensureVisible(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    final activeImage = imageWithLabel('Desk Lamp, image 2 of 2');
    final galleryBounds = tester.getRect(activeImage);
    await tester.pageBack();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(activeImage, findsOneWidget);
    expect(tester.getRect(activeImage), isNot(galleryBounds));
    expect(
      find.ancestor(of: activeImage, matching: find.byType(Hero)),
      findsNothing,
    );
    await tester.pumpAndSettle();
    expect(find.text('Explore'), findsOneWidget);
    expect(find.text('Garden Chair'), findsNothing);
    expect(tester.getRect(tileImage), tileBounds);

    final platform = tester.binding.platformDispatcher;
    addTearDown(platform.clearPlatformBrightnessTestValue);
    platform.platformBrightnessTestValue = Brightness.dark;
    await tester.pumpAndSettle();
    final darkTint = backgroundOf(tileImage);
    expect(darkTint, isNot(lightTint));
    await tester.tap(find.text('Desk Lamp'));
    await tester.pumpAndSettle();
    expect(backgroundOf(firstGalleryImage), darkTint);
  });

  testWidgets('retries after errors and empty responses', (tester) async {
    var attempts = 0;
    final failedRetry = Completer<List<Product>>();
    final successfulRetry = Completer<List<Product>>();
    await tester.pumpWidget(
      ProductExplorer(
        loadProducts: () async {
          attempts++;
          if (attempts == 1) throw StateError('Connection failed');
          if (attempts == 2) return failedRetry.future;
          if (attempts == 3) return [];
          return successfulRetry.future;
        },
      ),
    );
    await tester.runAsync(() => GoogleFonts.pendingFonts());
    await tester.pump();
    await tester.pumpAndSettle();
    expect(find.text('Could not load products'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pump();
    expect(find.byType(CatalogueSkeletonTile), findsWidgets);
    expect(find.text('Retry'), findsNothing);

    failedRetry.completeError(StateError('Connection still unavailable'));
    await tester.pumpAndSettle();
    expect(find.text('Could not load products'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('No products available'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pump();
    expect(find.byType(CatalogueSkeletonTile), findsWidgets);
    successfulRetry.complete([Product.fromJson(productFixture)]);
    await tester.pumpAndSettle();
    expect(find.byType(CatalogueSkeletonTile), findsNothing);
    expect(find.text('Desk Lamp'), findsOneWidget);
    expect(attempts, 4);
  });

  testWidgets(
    'pulls to refresh a short catalogue and keeps products on failure',
    (tester) async {
      final refresh = Completer<List<Product>>();
      final failedRefresh = Completer<List<Product>>();
      var requests = 0;
      await tester.pumpWidget(
        ProductExplorer(
          loadProducts: () async => switch (++requests) {
            1 => [Product.fromJson(productFixture)],
            2 => refresh.future,
            _ => failedRefresh.future,
          },
        ),
      );
      await tester.runAsync(() => GoogleFonts.pendingFonts());
      await tester.pumpAndSettle();

      Future<void> pull() async {
        await tester.drag(find.byType(CustomScrollView), const Offset(0, 350));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 250));
      }

      await pull();
      expect(requests, 2);
      expect(find.text('Desk Lamp'), findsOneWidget);
      expect(find.byType(CatalogueSkeletonTile), findsNothing);
      refresh.complete([
        Product.fromJson({...productFixture, 'title': 'New Lamp'}),
      ]);
      await tester.pumpAndSettle();
      expect(find.text('New Lamp'), findsOneWidget);

      await pull();
      expect(requests, 3);
      failedRefresh.completeError(StateError('Offline'));
      await tester.pumpAndSettle();
      expect(find.text('New Lamp'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('uses static placeholders when reduced motion is enabled', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(280, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final platform = tester.binding.platformDispatcher;
    platform.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
      disableAnimations: true,
    );
    platform.platformBrightnessTestValue = Brightness.dark;
    addTearDown(platform.clearAccessibilityFeaturesTestValue);
    addTearDown(platform.clearPlatformBrightnessTestValue);

    final pending = Completer<List<Product>>();
    await tester.pumpWidget(
      ProductExplorer(loadProducts: () => pending.future),
    );
    await tester.runAsync(() => GoogleFonts.pendingFonts());
    await tester.pumpAndSettle();
    expect(find.byType(CatalogueSkeletonTile), findsWidgets);
    expect(find.byType(ShaderMask), findsNothing);
    expect(tester.takeException(), isNull);

    pending.complete([]);
    await tester.pumpAndSettle();
  });

  testWidgets('clears search filters on a narrow screen with enlarged text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(280, 640);
    tester.view.devicePixelRatio = 1;
    final platform = tester.binding.platformDispatcher;
    platform.textScaleFactorTestValue = 2.5;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(platform.clearTextScaleFactorTestValue);

    final product = Product.fromJson({
      ...productFixture,
      'images': ['', null],
      'thumbnail': 'https://example.test/lamp.png',
    });
    await tester.pumpWidget(
      ProductExplorer(loadProducts: () async => [product]),
    );
    await tester.runAsync(() => GoogleFonts.pendingFonts());
    await tester.pumpAndSettle();
    final search = find.byType(TextField);
    await tester.enterText(search, 'missing');
    await tester.pumpAndSettle();
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Clear filters').hitTestable(),
      180,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Clear filters'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(CustomScrollView), const Offset(0, 750));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(search).controller?.text, isEmpty);
    final title = find.text(product.title);
    await tester.scrollUntilVisible(
      title.hitTestable(),
      180,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(title);
    await tester.pumpAndSettle();
    final galleryImage = find.descendant(
      of: find.byType(PageView),
      matching: find.byType(ProductImage),
    );
    expect(tester.widget<ProductImage>(galleryImage).url, product.thumbnail);
    expect(tester.takeException(), isNull);
  });
}
