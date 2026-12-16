import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import 'providers/evently_store.dart';
import 'services/catalog_api.dart';
import 'services/local_storage.dart';
import 'services/profile_api.dart';
import 'screens/shell.dart';
import 'widgets/brand.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = LocalStorage();
  final client = http.Client();
  final store = EventlyStore(
    CatalogApi(client),
    storage,
    dark: await storage.readTheme(),
    initial: await storage.readList(),
    mine: (await storage.readList(profile: true)).firstOrNull,
    profiles: ProfileApi.enabled ? ProfileApi(client, storage) : null,
  );
  store.refresh();
  runApp(ChangeNotifierProvider(create: (_) => store, child: const Evently()));
}

class Evently extends StatelessWidget {
  const Evently({super.key});
  @override
  Widget build(BuildContext context) {
    final dark = context.select<EventlyStore, bool>((s) => s.dark);
    return MaterialApp(
      title: 'Evently',
      locale: const Locale('ru'),
      supportedLocales: const [Locale('ru')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      debugShowCheckedModeBanner: false,
      theme: eventTheme(false),
      darkTheme: eventTheme(true),
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      home: const Shell(),
    );
  }
}
