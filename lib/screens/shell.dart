import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/evently_store.dart';
import '../widgets/products.dart';
import 'catalog.dart';
import 'details.dart';
import 'profile.dart';
import 'settings.dart';

int? productId(Uri uri) {
  if (uri.scheme != 'narxoz' ||
      uri.authority != 'store' ||
      uri.hasQuery ||
      uri.hasFragment ||
      !RegExp(r'^/product/[1-9][0-9]*$').hasMatch(uri.path)) {
    return null;
  }
  return int.tryParse(uri.pathSegments.last);
}

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int tab = 0;
  bool settingsOpened = false;
  StreamSubscription<Uri>? subscription;
  @override
  void initState() {
    super.initState();
    if (!kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS)) {
      subscription = AppLinks().uriLinkStream.listen(handle, onError: (_) {});
    }
  }

  Future<void> handle(Uri link) async {
    final id = productId(link);
    if (id == null) return;
    final store = context.read<EventlyStore>();
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    if (store.find(id) == null) await store.refresh();
    if (!mounted) return;
    final item = store.find(id);
    if (item != null) {
      openDetails(context, item);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Карточка по этой ссылке недоступна.')),
      );
    }
  }

  @override
  void dispose() {
    subscription?.cancel();
    super.dispose();
  }

  void select(int index) => setState(() {
    tab = index;
    settingsOpened |= index == 2;
  });
  Future<void> profile() async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const ProfileForm()),
    );
    if (changed == true && mounted) select(0);
  }

  @override
  Widget build(BuildContext context) {
    final count = context.select<EventlyStore, int>((s) => s.savedCount);
    final mine = context.select<EventlyStore, bool>((s) => s.mine != null);
    final error = context.select<EventlyStore, bool>((s) => s.writeFailed);
    final wide = MediaQuery.sizeOf(context).width >= 850;
    final labels = ['Каталог', 'Подборка', 'Настройки'];
    final icons = [
      const Icon(Icons.grid_view_rounded),
      Badge.count(
        count: count,
        isLabelVisible: count > 0,
        backgroundColor: ink,
        textColor: lime,
        child: const Icon(Icons.bookmark_outline_rounded),
      ),
      const Icon(Icons.tune_rounded),
    ];
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1088),
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: wide ? 18 : 10,
                  ),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.asset(
                          'assets/icon.png',
                          width: 34,
                          height: 34,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Flexible(
                        child: FittedBox(
                          child: Text(
                            'evently',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 27,
                              letterSpacing: -1.5,
                            ),
                          ),
                        ),
                      ),
                      const Spacer(),
                      if (wide) ...[
                        for (int i = 0; i < 3; i++)
                          TextButton.icon(
                            onPressed: () => select(i),
                            icon: icons[i],
                            label: Text(labels[i]),
                            style: TextButton.styleFrom(
                              foregroundColor: tab == i
                                  ? ink
                                  : Theme.of(context).colorScheme.onSurface,
                              backgroundColor: tab == i ? lime : null,
                            ),
                          ),
                        const Spacer(),
                      ],
                      if (MediaQuery.sizeOf(context).width < 370)
                        IconButton.filled(
                          tooltip: 'Анкета специалиста',
                          onPressed: profile,
                          icon: const Icon(Icons.person_add_alt_1),
                        )
                      else
                        TextButton.icon(
                          onPressed: profile,
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.white,
                            backgroundColor: ink,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 13,
                            ),
                          ),
                          icon: const Icon(
                            Icons.person_outline_rounded,
                            size: 18,
                          ),
                          label: Text(mine ? 'Моя анкета' : 'Специалистам'),
                        ),
                    ],
                  ),
                ),
                if (error)
                  const Text('Не удалось сохранить изменения на устройстве.'),
                Expanded(
                  child: IndexedStack(
                    index: tab,
                    children: [
                      const Catalog(),
                      Saved(onOpen: () => select(0)),
                      if (settingsOpened)
                        const Settings()
                      else
                        const SizedBox.shrink(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              selectedIndex: tab,
              onDestinationSelected: select,
              indicatorColor: lime,
              height: 70,
              destinations: [
                for (int i = 0; i < 3; i++)
                  NavigationDestination(icon: icons[i], label: labels[i]),
              ],
            ),
    );
  }
}

class Saved extends StatelessWidget {
  const Saved({required this.onOpen, super.key});
  final VoidCallback onOpen;
  @override
  Widget build(BuildContext context) {
    final items = context.watch<EventlyStore>().saved;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Моя подборка', style: heading),
        const SizedBox(height: 6),
        const Text('Цены и описания доступны без интернета.'),
        const SizedBox(height: 24),
        if (items.isEmpty) ...[
          const Icon(Icons.bookmark_border_rounded, size: 58),
          const SizedBox(height: 16),
          const Center(child: Text('Добавьте карточки из каталога.')),
          const SizedBox(height: 16),
          Center(
            child: FilledButton(
              onPressed: onOpen,
              child: const Text('Открыть каталог'),
            ),
          ),
        ] else
          ProductGrid(items),
      ],
    );
  }
}
