import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/product.dart';
import 'local_storage.dart';

class ProfileApi {
  ProfileApi(this.client, this.storage);
  final http.Client client;
  final LocalStorage storage;
  static const address = String.fromEnvironment('PROFILE_API');
  // The packaged local Python server can opt into directory mode without a rebuild.
  static bool get enabled =>
      address.isNotEmpty ||
      (kIsWeb &&
          const {'127.0.0.1', 'localhost'}.contains(Uri.base.host) &&
          Uri.base.queryParameters['directory'] == '1');
  Uri get url => Uri.base.resolve(address.isEmpty ? '/api/profiles' : address);
  Future<List<Product>> list() async {
    final res = await client.get(url).timeout(const Duration(seconds: 8));
    if (res.statusCode != 200) throw const FormatException();
    return (jsonDecode(utf8.decode(res.bodyBytes)) as List)
        .cast<Map<String, Object?>>()
        .map(Product.fromSavedJson)
        .toList();
  }

  Future<Product?> publish(Product? profile) async {
    var key = await storage.getKey();
    if (key == null) {
      final rng = Random.secure();
      key = base64UrlEncode(List.generate(32, (_) => rng.nextInt(256)));
      await storage.saveKey(key);
    }
    final response = await client
        .post(
          url,
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $key',
          },
          body: jsonEncode(profile),
        )
        .timeout(const Duration(seconds: 10));
    if (response.statusCode != 200) throw const FormatException();
    return profile == null
        ? null
        : Product.fromSavedJson(jsonDecode(utf8.decode(response.bodyBytes)));
  }
}
