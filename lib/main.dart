import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import 'providers/evently_store.dart';
import 'services/catalog_api.dart';
import 'services/local_storage.dart';
import 'services/profile_api.dart';
import 'screens/shell.dart';
import 'widgets/products.dart';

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
  ThemeData theme(bool dark) {
    final colors = ColorScheme.fromSeed(
      seedColor: const Color(0xff779644),
      brightness: dark ? Brightness.dark : Brightness.light,
      surface: dark ? const Color(0xff23261e) : Colors.white,
    );
    final bg = dark ? const Color(0xff191b16) : const Color(0xfff6f5f0);
    return ThemeData(
      fontFamily: 'Golos',
      colorScheme: colors,
      scaffoldBackgroundColor: bg,
      appBarTheme: AppBarTheme(backgroundColor: bg),
      navigationBarTheme: NavigationBarThemeData(
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? ink
                : colors.onSurface,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 52),
          backgroundColor: lime,
          foregroundColor: ink,
          textStyle: const TextStyle(
            fontFamily: 'Golos',
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dark = context.select<EventlyStore, bool>((s) => s.dark);
    return MaterialApp(
      title: 'Evently',
      locale: const Locale('ru'),
      supportedLocales: const [Locale('ru')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      debugShowCheckedModeBanner: false,
      theme: theme(false),
      darkTheme: theme(true),
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      home: const Shell(),
    );
  }
}
