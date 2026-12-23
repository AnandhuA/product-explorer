import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:product_explorer/repository/product_repository.dart';

import 'product_fixture.dart';

void main() {
  test('requests the full catalogue and parses product details', () async {
    final client = MockClient((request) async {
      expect(request.method, 'GET');
      expect(request.url, Uri.parse('https://dummyjson.com/products?limit=0'));
      return http.Response(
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
      final client = MockClient((_) async {
        return http.Response(
          jsonEncode({
            'products': [minimal],
          }),
          200,
        );
      });
      final empty = MockClient(
        (_) async => http.Response('{"products":[]}', 200),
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
    final unavailable = MockClient(
      (_) async => http.Response('Unavailable', 503),
    );
    final invalid = MockClient((_) async => http.Response('not JSON', 200));
    addTearDown(unavailable.close);
    addTearDown(invalid.close);

    await expectLater(
      ProductRepository(unavailable).fetchProducts(),
      throwsA(isA<http.ClientException>()),
    );
    await expectLater(
      ProductRepository(invalid).fetchProducts(),
      throwsFormatException,
    );
  });
}
