import 'dart:convert';

import 'package:evently/models/product.dart';
import 'package:evently/services/local_storage.dart';

class MemoryStorage implements LocalStorage {
  String data = '[]';
  bool dark = false;
  @override
  Future<void> writeTheme(bool value) async {
    dark = value;
  }

  @override
  Future<void> writeList(List<Product> items, {bool profile = false}) async {
    data = jsonEncode(items);
  }

  @override
  Future<String?> readNote() async => null;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
