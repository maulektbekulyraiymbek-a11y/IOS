import 'dart:async';
import 'dart:convert';

import 'package:evently/main.dart';
import 'package:evently/providers/evently_store.dart';
import 'package:evently/services/catalog_api.dart';

import 'memory.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets(
    'Network failure keeps local services usable. Retry shows the live feed.',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1100, 900);
      addTearDown(tester.view.reset);
      var calls = 0;
      final first = Completer<http.Response>();
      final api = CatalogApi(
        MockClient((request) async {
          if (++calls == 1) return first.future;
          return http.Response(
            jsonEncode({
              'products': [
                {
                  'id': 109,
                  'title': 'Monopod',
                  'price': 19.99,
                  'thumbnail': 'https://example.org/stand.png',
                  'description': 'Tripod',
                },
              ],
            }),
            200,
          );
        }),
      );
      final store = EventlyStore(api, MemoryStorage());
      store.refresh();
      await tester.pumpWidget(
        ChangeNotifierProvider.value(value: store, child: const Evently()),
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Арман Садыков'), findsOneWidget);
      await tester.tap(find.text('Оборудование'));
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      first.complete(http.Response('', 503));
      await tester.pumpAndSettle();
      expect(find.text('Повторить'), findsOneWidget);
      await tester.tap(find.text('Специалисты'));
      await tester.pumpAndSettle();
      expect(find.text('Арман Садыков'), findsOneWidget);
      await tester.tap(find.text('Оборудование'));
      await tester.pumpAndSettle();
      expect(find.text('Арман Садыков'), findsNothing);
      await tester.tap(find.text('Повторить'));
      await tester.pumpAndSettle();
      expect(find.text('Monopod'), findsOneWidget);
      expect(find.text('Повторить'), findsNothing);
      expect(calls, 2);
      store.dispose();
    },
  );
}
