import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:product_explorer/repositories/product_repository.dart';

import 'dio_fixture.dart';
import 'product_fixture.dart';

void main() {
  test('requests the full catalogue and parses product details', () async {
    final client = mockDio((request) async {
      expect(request.method, 'GET');
      expect(request.uri, Uri.parse('https://dummyjson.com/products?limit=0'));
      return ResponseBody.fromString(
        jsonEncode({
          'products': [productFixture],
        }),
        200,
      );
    });
    addTearDown(client.close);

    final product = (await ProductRepository(client).fetchProducts()).single;
    expect(product.id, 12);
    expect(product.displayPrice, r'$29.00');
    expect(product.displayCategory, 'Home Decoration');
    expect(product.images, hasLength(2));
    expect(product.discount, 10);
    expect(product.stock, 14);
    expect(product.brand, 'Example Brand');
    expect(product.shipping, 'Ships in 3 business days');
  });

  test(
    'accepts missing optional fields and preserves an empty catalogue',
    () async {
      final minimal = Map<String, dynamic>.of(productFixture)
        ..remove('brand')
        ..remove('images');
      final client = mockDio((_) async {
        return ResponseBody.fromString(
          jsonEncode({
            'products': [minimal],
          }),
          200,
        );
      });
      final empty = mockDio(
        (_) async => ResponseBody.fromString('{"products":[]}', 200),
      );
      addTearDown(client.close);
      addTearDown(empty.close);

      final product = (await ProductRepository(client).fetchProducts()).single;
      expect(product.brand, isNull);
      expect(product.images, isEmpty);
      expect(await ProductRepository(empty).fetchProducts(), isEmpty);
    },
  );

  test('surfaces HTTP failures and invalid responses', () async {
    final unavailable = mockDio(
      (_) async => ResponseBody.fromString('Unavailable', 503),
    );
    final invalid = mockDio(
      (_) async => ResponseBody.fromString('not JSON', 200),
    );
    addTearDown(unavailable.close);
    addTearDown(invalid.close);

    await expectLater(
      ProductRepository(unavailable).fetchProducts(),
      throwsA(isA<DioException>()),
    );
    await expectLater(
      ProductRepository(invalid).fetchProducts(),
      throwsFormatException,
    );
  });

  test('rejects malformed catalogue rows and duplicate IDs', () async {
    final invalidBodies = [
      {'products': null},
      {
        'products': [null],
      },
      {
        'products': [
          {...productFixture, 'price': 'invalid'},
        ],
      },
      {
        'products': [productFixture, productFixture],
      },
    ];

    for (final body in invalidBodies) {
      final client = mockDio(
        (_) async => ResponseBody.fromString(jsonEncode(body), 200),
      );
      try {
        await expectLater(
          ProductRepository(client).fetchProducts(),
          throwsFormatException,
        );
      } finally {
        client.close();
      }
    }
  });

  test('filters blank and non-string gallery entries', () async {
    final client = mockDio(
      (_) async => ResponseBody.fromString(
        jsonEncode({
          'products': [
            {
              ...productFixture,
              'images': ['', null, '  https://example.test/image.png  '],
            },
          ],
        }),
        200,
      ),
    );
    addTearDown(client.close);
    final product = (await ProductRepository(client).fetchProducts()).single;
    expect(product.images, ['https://example.test/image.png']);
  });
}
