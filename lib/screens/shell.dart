import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/evently_store.dart';
import '../widgets/brand.dart';
import 'saved.dart';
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
  final catalog = GlobalKey<CatalogState>();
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
    if (changed == true && mounted) {
      select(0);
      catalog.currentState?.reset();
    }
  }

  @override
  Widget build(BuildContext context) {
    final count = context.select<EventlyStore, int>((s) => s.savedCount);
    final mine = context.select<EventlyStore, bool>((s) => s.mine != null);
    final error = context.select<EventlyStore, bool>((s) => s.writeFailed);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final colors = Theme.of(context).colorScheme;
    final width = MediaQuery.sizeOf(context).width;
    final wide =
        width >= 880 && MediaQuery.textScalerOf(context).scale(14) < 17;
    const labels = ['Каталог', 'Подборка', 'Настройки'];
    final icons = [
      const Icon(Icons.grid_view_rounded),
      Badge.count(
        count: count,
        isLabelVisible: count > 0,
        backgroundColor: violet,
        textColor: Colors.white,
        child: Icon(
          tab == 1 ? Icons.favorite_rounded : Icons.favorite_border_rounded,
        ),
      ),
      const Icon(Icons.settings_outlined),
    ];
    return Scaffold(
      body: SafeArea(
        child: CenterColumn(
          width: frameWidth,
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: gutter(width),
                  vertical: wide ? 19 : 10,
                ),
                child: Row(
                  children: [
                    Flexible(
                      flex: 3,
                      child: InkWell(
                        onTap: () {
                          select(0);
                          catalog.currentState?.reset();
                        },
                        child: const Wordmark(),
                      ),
                    ),
                    const Spacer(flex: 2),
                    if (wide) ...[
                      for (int i = 0; i < 3; i++)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: TextButton.icon(
                            onPressed: () => select(i),
                            icon: i == 1 ? icons[i] : null,
                            label: Text(labels[i]),
                            style: TextButton.styleFrom(
                              foregroundColor: tab == i
                                  ? colors.primary
                                  : colors.onSurface,
                              textStyle: TextStyle(
                                fontFamily: 'Golos',
                                fontWeight: tab == i
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                fontSize: 15,
                              ),
                            ),
                          ),
                        ),
                      const Spacer(flex: 2),
                    ],
                    IconButton(
                      tooltip: dark ? 'Светлая тема' : 'Тёмная тема',
                      onPressed: () =>
                          context.read<EventlyStore>().setDark(!dark),
                      icon: Icon(
                        dark
                            ? Icons.light_mode_outlined
                            : Icons.dark_mode_outlined,
                        size: 22,
                      ),
                    ),
                    SizedBox(width: wide ? 16 : 6),
                    if (width < 350 ||
                        MediaQuery.textScalerOf(context).scale(14) > 18)
                      IconButton.filled(
                        tooltip: 'Анкета специалиста',
                        onPressed: profile,
                        icon: const Icon(Icons.person_add_alt_1),
                      )
                    else
                      FilledButton.icon(
                        onPressed: profile,
                        style: FilledButton.styleFrom(
                          shape: const StadiumBorder(),
                          minimumSize: Size(40, wide ? 46 : 39),
                          foregroundColor: colors.surface,
                          backgroundColor: colors.onSurface,
                          padding: EdgeInsets.symmetric(
                            horizontal: wide ? 21 : 14,
                          ),
                          textStyle: TextStyle(
                            fontFamily: 'Golos',
                            fontSize: wide ? 15 : 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        icon: const Icon(Icons.north_east_rounded, size: 17),
                        iconAlignment: IconAlignment.end,
                        label: Text(mine ? 'Моя анкета' : 'Я специалист'),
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
                    Catalog(key: catalog),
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
      bottomNavigationBar: wide
          ? null
          : Material(
              color: colors.surface,
              child: SafeArea(
                top: false,
                child: Container(
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(color: colors.outlineVariant),
                    ),
                  ),
                  child: Row(
                    children: [
                      for (int i = 0; i < 3; i++)
                        Expanded(
                          child: InkWell(
                            onTap: () => select(i),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 10,
                                horizontal: 3,
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconTheme(
                                    data: IconThemeData(
                                      size: 23,
                                      color: tab == i
                                          ? colors.primary
                                          : colors.onSurfaceVariant,
                                    ),
                                    child: icons[i],
                                  ),
                                  const SizedBox(height: 4),
                                  FittedBox(
                                    child: Text(
                                      labels[i],
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 12,
                                        color: tab == i
                                            ? colors.primary
                                            : colors.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
