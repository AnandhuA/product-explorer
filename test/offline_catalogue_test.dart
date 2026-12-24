import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive/hive.dart';
import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:product_explorer/main.dart';
import 'package:product_explorer/models/product.dart';
import 'package:product_explorer/repositories/offline_catalogue_cache.dart';
import 'package:product_explorer/repositories/product_image_file_service.dart';
import 'package:product_explorer/repositories/product_photos.dart';
import 'package:product_explorer/widgets/cached_product_photo.dart';
import 'package:product_explorer/widgets/catalogue_shimmer.dart';

import 'dio_fixture.dart';
import 'product_fixture.dart';

const thumbnail = 'https://example.test/thumb.png';
const gallery = 'https://example.test/gallery.png';

final product = Product.fromJson({
  ...productFixture,
  'thumbnail': thumbnail,
  'images': [thumbnail, gallery],
});

void main() {
  late Directory directory;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('product_explorer_hive_');
    Hive.init(directory.path);
  });

  tearDown(() async {
    await Hive.close();
    await directory.delete(recursive: true);
  });

  test(
    'reopens Hive with the full catalogue and resumes missing photos',
    () async {
      final bytes = await File('web/favicon.png').readAsBytes();
      final requested = <String>[];
      var galleryAvailable = false;
      final client = mockDio((request) async {
        final url = request.uri.toString();
        requested.add(url);
        if (url == gallery && !galleryAvailable) {
          return ResponseBody.fromString('Unavailable', 503);
        }
        return ResponseBody.fromBytes(
          bytes,
          200,
          headers: {
            'content-type': ['image/png'],
          },
        );
      });
      addTearDown(client.close);
      final first = await OfflineCatalogueCache.open();
      expect(first.readCatalogue(), isNull);
      await first.saveCatalogue([product]);
      final firstPhotos = ProductPhotos(first, client);
      final warming = firstPhotos.warmCatalogue([product]);
      final displayResponse = await ProductImageFileService(firstPhotos)
          .get(thumbnail);
      expect(displayResponse.statusCode, 200);
      expect(await displayResponse.content.single, bytes);
      await warming;
      expect(requested, [thumbnail, gallery]);
      firstPhotos.dispose();
      await first.close();

      final reopened = await OfflineCatalogueCache.open();
      final restored = reopened.readCatalogue()!;
      expect(restored.single.toJson(), product.toJson());
      expect(await reopened.readPhoto(thumbnail), bytes);
      expect(await reopened.readPhoto(gallery), isNull);

      galleryAvailable = true;
      final reopenedPhotos = ProductPhotos(reopened, client);
      await reopenedPhotos.warmCatalogue(restored);
      expect(requested, [thumbnail, gallery, gallery]);
      expect(await reopened.readPhoto(gallery), bytes);
      reopenedPhotos.dispose();
      await reopened.close();
    },
  );

  testWidgets('updates the missing-image placeholder when its photo is saved', (
    tester,
  ) async {
    final photos = _NotifyingPhotos();
    addTearDown(photos.updates.close);
    final bytes = (await tester.runAsync(
      () => File('web/favicon.png').readAsBytes(),
    ))!;

    await tester.pumpWidget(
      MaterialApp(
        home: CachedProductPhoto(
          source: thumbnail,
          photos: photos,
          placeholder: const Icon(Icons.image_not_supported_outlined),
          frameBuilder: (_, child, _, _) => child,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.image_not_supported_outlined), findsOneWidget);
    expect(find.byType(Image), findsNothing);

    photos.bytes = bytes;
    photos.updates.add(thumbnail);
    await tester.pumpAndSettle();
    expect(find.byType(Image), findsOneWidget);
    expect(find.byIcon(Icons.image_not_supported_outlined), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows cached products and photos when a refresh fails', (
    tester,
  ) async {
    final cache = (await tester.runAsync(() async {
      final bytes = await File('web/favicon.png').readAsBytes();
      return _MemoryCatalogueCache(bytes);
    }))!;
    var refreshes = 0;
    final client = mockDio((request) async {
      fail('Cached photos should not request ${request.uri}');
    });
    addTearDown(client.close);

    await tester.pumpWidget(
      ProductExplorer(
        cache: cache,
        dio: client,
        loadProducts: () async {
          refreshes++;
          throw const SocketException('offline');
        },
      ),
    );
    await tester.runAsync(() async {
      await GoogleFonts.pendingFonts();
    });
    await tester.pumpAndSettle();
    expect(find.text('Desk Lamp'), findsOneWidget);
    expect(find.byType(CatalogueSkeletonTile), findsNothing);
    expect(
      find.text('Showing saved products. Could not refresh.'),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(CachedProductPhoto),
        matching: find.byType(Image),
      ),
      findsWidgets,
    );

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(refreshes, 2);
    expect(find.text('Desk Lamp'), findsOneWidget);
    await tester.tap(find.text('Desk Lamp'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Next image'));
    await tester.pumpAndSettle();
    await tester.pumpAndSettle();
    expect(find.text('2 / 2'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(CachedProductPhoto),
        matching: find.byType(Image),
      ),
      findsWidgets,
    );
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}

class _MemoryCatalogueCache extends Fake implements OfflineCatalogueCache {
  _MemoryCatalogueCache(this.bytes);

  final Uint8List bytes;

  @override
  List<Product> readCatalogue() => [product];

  @override
  Future<Uint8List?> readPhoto(String url) async => bytes;

  @override
  Future<void> close() async {}
}

class _NotifyingPhotos extends Fake implements ProductPhotos {
  final updates = StreamController<String>.broadcast();
  Uint8List? bytes;

  @override
  Stream<String> get savedPhotos => updates.stream;

  @override
  Future<Uint8List?> load(String source) async => bytes;
}
