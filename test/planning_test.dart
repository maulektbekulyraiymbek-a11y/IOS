import 'package:evently/data/services.dart';
import 'package:evently/models/product.dart';
import 'package:evently/models/selection.dart';
import 'package:evently/providers/evently_store.dart';
import 'package:evently/services/catalog_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'memory.dart';

void main() {
  test('City, role, budget and event type combine with multi-word search', () {
    const selection = Selection(
      city: 'Алматы',
      role: 'Ведущий мероприятий',
      limit: 85000,
      event: 'Свадьбы',
    );
    expect(selection.apply(services, 'свадьбы  АРМАН'), [services.first]);
    expect(selection.withCity('Астана').apply(services, 'Арман'), isEmpty);
    expect(
      const Selection(limit: 84999).apply(services, 'Арман Садыков'),
      isEmpty,
    );
    final sorted = selection.withRole('Оборудование');
    expect(sorted.filterCount, 0);
    expect(sorted.apply(services, ''), isEmpty);
    final prices = const Selection(order: CatalogOrder.lowPrice)
        .apply(services, '')
        .map((e) => e.price)
        .toList();
    expect(prices, orderedEquals([...prices]..sort()));
  });

  test('Budget keeps tenge and US dollars separate when sharing', () {
    const item = Product(
      109,
      'Monopod',
      'Stand',
      12.50,
      'p',
      kind: ProductKind.equipment,
    );
    final plan = Estimate([services.first, services[1], item]);
    expect(plan.people, 145000);
    expect(plan.gear, 12.50);
    expect(plan.total, contains('₸ + \$12.50'));
    expect(plan.summary, contains('Арман Садыков'));
    expect(plan.summary, contains('Monopod'));
    expect(Estimate([item]).total, '\$12.50');
  });

  test(
    'Updating or deleting my profile also updates its saved entry',
    () async {
      final memory = MemoryStorage();
      final store = EventlyStore(
        CatalogApi(MockClient((_) async => http.Response('', 503))),
        memory,
      );
      addTearDown(store.dispose);
      const original = Product(
        9000,
        'Модель',
        'Показы',
        50000,
        'model',
        name: 'Арай',
        city: 'Алматы',
      );
      const changed = Product(
        9000,
        'Модель',
        'Показы',
        60000,
        'model',
        name: 'Арай',
        city: 'Алматы',
      );
      await store.updateProfile(original);
      await store.toggleSaved(original);
      await store.updateProfile(changed);
      expect(store.catalog.first, changed);
      expect(store.saved.single.price, 60000);
      await store.updateProfile(null);
      expect(store.find(9000), isNull);
      expect(store.savedCount, 0);
      expect(memory.data, '[]');
    },
  );
}
