import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/product.dart';

class CatalogApi {
  CatalogApi(this.client);
  final http.Client client;
  static final endpoint = Uri.https(
    'dummyjson.com',
    '/products/category/mobile-accessories',
    {'limit': '0', 'select': 'id,title,description,price,thumbnail,rating'},
  );
  static const allowed = {99, 101, 103, 109, 110, 111, 112};
  Future<List<Product>> fetch() async {
    final response = await client
        .get(endpoint)
        .timeout(const Duration(seconds: 12));
    if (response.statusCode != 200) {
      throw http.ClientException('HTTP ${response.statusCode}', endpoint);
    }
    final data =
        jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    final items = (data['products'] as List)
        .cast<Map<String, Object?>>()
        .where((j) => allowed.contains(j['id']))
        .map(Product.fromJson)
        .toList();
    if (items.isEmpty) throw const FormatException('Нет оборудования');
    return items;
  }

  void close() => client.close();
}
