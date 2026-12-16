import 'dart:async';
import 'dart:convert';

import 'package:evently/main.dart';
import 'package:evently/data/services.dart';
import 'package:evently/models/product.dart';
import 'package:evently/providers/evently_store.dart';
import 'package:evently/screens/shell.dart';
import 'package:evently/services/catalog_api.dart';
import 'package:evently/services/local_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'memory.dart';

const sample = {
  'id': 109,
  'title': 'Monopod',
  'price': 12,
  'thumbnail': 'https://example.org/photo',
  'rating': 4,
  'description': 'Stand',
};
http.Response success() => http.Response(
  jsonEncode({
    'products': [
      sample,
      {...sample, 'id': 102},
    ],
  }),
  200,
);

void main() {
  test('Restores snapshots, accepts integer and fractional prices and ignores corrupt data', () {
    for (final price in [12, 12.55]) {
      final p = Product.fromJson({...sample, 'price': price});
      expect(p.price, isA<double>());
      expect(
        LocalStorage.decodeList(jsonEncode([p])).single.toJson(),
        p.toJson(),
      );
    }
    expect(LocalStorage.decodeList('[{}]'), isEmpty);
    expect(LocalStorage.decodeList('bad'), isEmpty);
  });
  test('Accept only positive product links on the store host', () {
    expect(productId(Uri.parse('narxoz://store/product/109')), 109);
    for (final url in [
      'https://store/product/1',
      'narxoz://other/product/2',
      'narxoz://store/product/0',
      'narxoz://store/product/1/x',
      'narxoz://store/product/2?x=1',
    ]) {
      expect(productId(Uri.parse(url)), isNull);
    }
  });
  test('Coalesces refresh, handles 503 and malformed JSON, then restores an offline bookmark', () async {
    var calls = 0;
    final gate = Completer<http.Response>();
    final api = CatalogApi(
      MockClient(
        (_) async => switch (++calls) {
          1 => gate.future,
          2 => http.Response('not json', 200),
          _ => success(),
        },
      ),
    );
    final memory = MemoryStorage();
    final store = EventlyStore(api, memory);
    final first = store.refresh();
    expect(store.refresh(), same(first));
    expect(store.status, CatalogStatus.loading);
    gate.complete(http.Response('', 503));
    await first;
    expect(store.status, CatalogStatus.error);
    await store.refresh();
    expect(store.status, CatalogStatus.error);
    await store.refresh();
    expect(store.equipment.single.title, 'Monopod');
    store.toggleSaved(services.first);
    store.toggleSaved(store.equipment.single);
    store.toggleSaved(services.first);
    await store.setDark(true);
    final restored = EventlyStore(
      api,
      memory,
      dark: memory.dark,
      initial: LocalStorage.decodeList(memory.data),
    );
    expect(restored.dark, isTrue);
    expect(restored.saved.single.id, 109);
    expect(restored.find(109)?.description, 'Stand');
    restored.dispose();
    store.dispose();
  });
  for (final width in [280, 320, 360, 390, 620, 850, 1200]) {
    testWidgets('Navigation, bookmarks and layout at $width', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width.toDouble(), 820);
      addTearDown(tester.view.reset);
      final store = EventlyStore(
        CatalogApi(MockClient((_) async => http.Response('', 500))),
        MemoryStorage(),
      );
      await store.refresh();
      await tester.pumpWidget(
        ChangeNotifierProvider.value(value: store, child: const Evently()),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.ensureVisible(find.text('Арман Садыков'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Арман Садыков'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Добавить в подборку'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Добавить в подборку'));
      await tester.pumpAndSettle();
      expect(store.savedCount, 1);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('1'), findsOneWidget);
      await tester.tap(find.text('Подборка'));
      await tester.pumpAndSettle();
      expect(find.text('Арман Садыков'), findsOneWidget);
      await tester.tap(find.byTooltip('Убрать из подборки'));
      await tester.pumpAndSettle();
      expect(find.text('Открыть каталог'), findsOneWidget);
      await tester.tap(find.text('Настройки'));
      await tester.pumpAndSettle();
      expect(find.text('Личная заметка'), findsOneWidget);
      await tester.tap(find.text('Каталог').last);
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView).first, const Offset(0, 1250));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '  мобилог ');
      await tester.pump(const Duration(milliseconds: 299));
      expect(find.text('Арман Садыков'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 2));
      expect(find.text('Мобилограф'), findsOneWidget);
      expect(find.text('Арман Садыков'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }
}
