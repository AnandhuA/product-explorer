import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';

import '../models/product.dart';
import '../utils/app_constants.dart';

class ProductRepository {
  const ProductRepository(this.client);

  final Dio client;

  Future<List<Product>> fetchProducts() async {
    final url = Uri.https(
      AppConstants.catalogueHost,
      AppConstants.cataloguePath,
      AppConstants.catalogueQuery,
    );
    final cancellation = CancelToken();
    final response = await client
        .getUri<String>(
          url,
          cancelToken: cancellation,
          options: Options(
            responseType: ResponseType.plain,
            validateStatus: (status) => status == 200,
          ),
        )
        .timeout(
          AppConstants.catalogueTimeout,
          onTimeout: () {
            cancellation.cancel('Catalogue request timed out');
            throw TimeoutException(
              'Catalogue request timed out',
              AppConstants.catalogueTimeout,
            );
          },
        );
    return decodeCatalogue(response.data ?? '');
  }

  static List<Product> decodeCatalogue(String source) {
    final body = jsonDecode(source);
    if (body is! Map<String, dynamic> || body['products'] is! List<dynamic>) {
      throw const FormatException('Expected a products array');
    }

    final rows = body['products'] as List<dynamic>;
    final products = <Product>[];
    final ids = <int>{};
    for (final (index, row) in rows.indexed) {
      if (row is! Map<String, dynamic>) {
        throw FormatException('Expected an object for product at index $index');
      }
      final Product product;
      try {
        product = Product.fromJson(row);
      } on TypeError {
        throw FormatException('Invalid fields for product at index $index');
      }
      if (!ids.add(product.id)) {
        throw FormatException('Duplicate product ID: ${product.id}');
      }
      products.add(product);
    }
    return List.unmodifiable(products);
  }
}
