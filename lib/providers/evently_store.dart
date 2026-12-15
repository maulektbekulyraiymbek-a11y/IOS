import 'package:flutter/foundation.dart';

import '../data/services.dart';
import '../models/product.dart';
import '../services/catalog_api.dart';
import '../services/local_storage.dart';
import '../services/profile_api.dart';

enum CatalogStatus { loading, success, error }

class EventlyStore extends ChangeNotifier {
  EventlyStore(
    this.api,
    this.storage, {
    this.profiles,
    this.dark = false,
    List<Product> initial = const [],
    this.mine,
  }) : _saved = {for (final product in initial) product.id: product};
  final CatalogApi api;
  final ProfileApi? profiles;
  final LocalStorage storage;
  bool dark, writeFailed = false, profilesFailed = false;
  Product? mine;
  final Map<int, Product> _saved;
  List<Product> equipment = const [], _people = const [];
  CatalogStatus status = CatalogStatus.loading;
  List<Product> get saved => _saved.values.toList();
  bool contains(int id) => _saved.containsKey(id);
  int get savedCount => _saved.length;
  List<Product> get catalog => [
    ?mine,
    ..._people.where((p) => p.id != mine?.id),
    ...services,
    ...equipment,
  ];
  Product? find(int id) =>
      catalog.where((p) => p.id == id).firstOrNull ?? _saved[id];
  bool _closed = false;
  void _changed() {
    if (!_closed) notifyListeners();
  }

  Future<void>? _pending;
  Future<void> refresh() =>
      _pending ??= _load().whenComplete(() => _pending = null);
  Future<void> _load() async {
    status = CatalogStatus.loading;
    _changed();
    await Future.wait([
      _loadEquipment(),
      if (profiles != null) _loadProfiles(),
    ]);
  }

  Future<void> _loadEquipment() async {
    try {
      equipment = await api.fetch();
      status = CatalogStatus.success;
    } catch (_) {
      status = CatalogStatus.error;
    }
    _changed();
  }

  int _revision = 0;
  Future<void> _loadProfiles() async {
    final revision = _revision;
    try {
      final people = await profiles!.list();
      if (revision == _revision) _people = people;
      profilesFailed = false;
    } catch (_) {
      profilesFailed = true;
    }
    _changed();
  }

  // Serialize writes so a slow earlier snapshot cannot replace a later one.
  Future<void> _queue = Future.value();
  Future<void> _persist() {
    final snapshot = saved, theme = dark;
    _changed();
    return _queue = _queue.then((_) async {
      try {
        await storage.writeTheme(theme);
        await storage.writeList(snapshot);
        writeFailed = false;
      } catch (_) {
        writeFailed = true;
      }
      _changed();
    });
  }

  Future<void> setDark(bool value) {
    dark = value;
    return _persist();
  }

  Future<void> toggleSaved(Product product) {
    if (_saved.remove(product.id) == null) _saved[product.id] = product;
    return _persist();
  }

  Future<void> updateProfile(Product? draft) async {
    final product = profiles == null ? draft : await profiles!.publish(draft);
    _revision++;
    _people = _people.where((p) => p.id != mine?.id).toList();
    if (mine != null && contains(mine!.id)) {
      _saved.remove(mine!.id);
      if (product != null) _saved[product.id] = product;
      await _persist();
    }
    mine = product;
    _changed();
    await storage.writeList([?product], profile: true);
  }

  @override
  void dispose() {
    _closed = true;
    api.close();
    super.dispose();
  }
}
