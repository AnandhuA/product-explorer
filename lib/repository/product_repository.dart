import 'dart:convert';

import 'package:http/http.dart' as http;

import '../model/product.dart';

class ProductRepository {
  const ProductRepository(this.client);

  final http.Client client;

  Future<List<Product>> fetchProducts() async {
    final url = Uri.https('dummyjson.com', '/products', {'limit': '0'});
    final response = await client.get(url).timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw http.ClientException(
        'Catalogue request failed: ${response.statusCode}',
        url,
      );
    }
    final body =
        jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    final products = body['products'] as List<dynamic>;
    return List.unmodifiable(
      products.map((item) => Product.fromJson(item as Map<String, dynamic>)),
    );
  }
}
