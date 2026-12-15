import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/product.dart';

class LocalStorage {
  final _prefs = SharedPreferencesAsync();
  final _vault = const FlutterSecureStorage();
  static const _theme = 'app_theme_dark_mode',
      _saved = 'evently_saved_products_v1',
      _note = 'evently_private_note',
      _profile = 'evently_profile';
  Future<bool> readTheme() async {
    try {
      return await _prefs.getBool(_theme) ?? false;
    } catch (_) {
      return false;
    }
  }

  static List<Product> decodeList(String? raw) {
    try {
      return (jsonDecode(raw ?? '[]') as List)
          .cast<Map<String, Object?>>()
          .map(Product.fromSavedJson)
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<List<Product>> readList({bool profile = false}) async {
    try {
      return decodeList(await _prefs.getString(profile ? _profile : _saved));
    } catch (_) {
      return [];
    }
  }

  Future<void> writeTheme(bool value) => _prefs.setBool(_theme, value);
  Future<void> writeList(List<Product> items, {bool profile = false}) =>
      _prefs.setString(profile ? _profile : _saved, jsonEncode(items));
  Future<String?> readNote() => _vault.read(key: _note);
  Future<void> writeNote(String text) => text.trim().isEmpty
      ? _vault.delete(key: _note)
      : _vault.write(key: _note, value: text.trim());
  Future<String?> getKey() => _vault.read(key: 'profile_key');
  Future<void> saveKey(String key) =>
      _vault.write(key: 'profile_key', value: key);
}
