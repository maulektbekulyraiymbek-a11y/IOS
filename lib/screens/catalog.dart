import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/selection.dart';
import '../providers/evently_store.dart';
import '../widgets/brand.dart';
import '../widgets/filters.dart';
import '../widgets/masthead.dart';
import '../widgets/products.dart';

const categories = <String?, (String, IconData)>{
  null: ('Все', Icons.grid_view_rounded),
  'Ведущий мероприятий': ('Ведущие', Icons.mic_none_rounded),
  'Фотограф': ('Фотографы', Icons.photo_camera_outlined),
  'Видеограф': ('Видеографы', Icons.videocam_outlined),
  'Диджей': ('Диджеи', Icons.headphones_rounded),
  'Организатор мероприятий': ('Организаторы', Icons.event_available_rounded),
  'Мобилограф': ('Мобилографы', Icons.smartphone),
  'Модель': ('Модели', Icons.auto_awesome_outlined),
  'Хостес': ('Хостес', Icons.waving_hand_outlined),
  'Вокалистка': ('Вокалисты', Icons.music_note_outlined),
  'Кавер-группа': ('Группы', Icons.groups_outlined),
};

class Catalog extends StatefulWidget {
  const Catalog({super.key});
  @override
  State<Catalog> createState() => CatalogState();
}

class CatalogState extends State<Catalog> {
  final input = TextEditingController();
  final scroll = ScrollController();
  final chips = ScrollController();
  final listing = GlobalKey();
  Timer? timer;
  String query = '';
  Selection filters = const Selection();

  @override
  void dispose() {
    timer?.cancel();
    input.dispose();
    scroll.dispose();
    chips.dispose();
    super.dispose();
  }

  void search(String value) {
    timer?.cancel();
    if (value.isEmpty) {
      setState(() => query = '');
      return;
    }
    timer = Timer(
      const Duration(milliseconds: 300),
      () => setState(() => query = value.trim()),
    );
  }

  void reset() {
    timer?.cancel();
    input.clear();
    if (scroll.hasClients) scroll.jumpTo(0);
    if (chips.hasClients) chips.jumpTo(0);
    setState(() {
      query = '';
      filters = const Selection();
    });
  }

  void submit() {
    timer?.cancel();
    FocusScope.of(context).unfocus();
    setState(() => query = input.text.trim());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = listing.currentContext;
      if (target != null) {
        Scrollable.ensureVisible(
          target,
          duration: const Duration(milliseconds: 320),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void change(Selection value) => setState(() => filters = value);
  Future<void> filter(List<String> cities) async {
    final value = await showModalBottomSheet<Selection>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      constraints: BoxConstraints(
        maxWidth: 560,
        maxHeight: MediaQuery.sizeOf(context).height * .89,
      ),
      builder: (_) => SafeArea(child: Filters(filters, cities)),
    );
    if (mounted && value != null) change(value);
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<EventlyStore>();
    final results = filters.apply(store.catalog, query);
    final cities =
        store.catalog
            .where((p) => p.isService)
            .map((p) => p.city)
            .toSet()
            .toList()
          ..sort();
    if (filters.city != null && !cities.contains(filters.city)) {
      cities.add(filters.city!);
    }
    final colors = Theme.of(context).colorScheme;
    final w = MediaQuery.sizeOf(context).width;
    final small = w < 700;
    final active =
        filters.filterCount > 0 || filters.order != CatalogOrder.recommended;
    final gear = filters.equipment;
    final inset = gutter(w);
    return RefreshIndicator(
      onRefresh: store.refresh,
      child: ListView(
        key: const PageStorageKey('catalog'),
        controller: scroll,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(inset, small ? 5 : 13, inset, 38),
        children: [
          Masthead(
            search: EventSearch(
              controller: input,
              search: search,
              submit: submit,
              cities: cities,
              selection: filters,
              change: change,
            ),
          ),
          SizedBox(height: small ? 21 : 32),
          Row(
            key: listing,
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final isGear in [false, true])
                        Padding(
                          padding: EdgeInsets.only(right: small ? 15 : 26),
                          child: InkWell(
                            onTap: () => change(
                              filters.withRole(isGear ? 'Оборудование' : null),
                            ),
                            child: Text(
                              isGear ? 'Оборудование' : 'Специалисты',
                              style: heading.copyWith(
                                fontSize: small ? (w < 380 ? 18 : 21) : 31,
                                letterSpacing: small ? -.8 : -1.3,
                                color: isGear == gear
                                    ? colors.onSurface
                                    : colors.onSurfaceVariant.withValues(
                                        alpha: .67,
                                      ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              if (!small)
                PopupMenuButton<CatalogOrder>(
                  tooltip: 'Сортировка',
                  onSelected: (value) => change(filters.withOrder(value)),
                  itemBuilder: (_) => [
                    for (final entry in orders.entries)
                      if (!gear || entry.key != CatalogOrder.experience)
                        CheckedPopupMenuItem(
                          value: entry.key,
                          checked: filters.order == entry.key,
                          child: Text(entry.value),
                        ),
                  ],
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 13,
                      vertical: 10,
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.swap_vert_rounded, size: 20),
                        const SizedBox(width: 7),
                        Text(
                          orders[filters.order]!,
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ),
                ),
              if (gear)
                IconButton(
                  tooltip: 'Обновить',
                  onPressed: store.refresh,
                  icon: const Icon(Icons.refresh_rounded),
                ),
              if (small)
                IconButton(
                  tooltip: 'Фильтры',
                  onPressed: () => filter(cities),
                  icon: Badge(
                    isLabelVisible: active,
                    backgroundColor: violet,
                    child: const Icon(Icons.tune_rounded),
                  ),
                )
              else
                OutlinedButton.icon(
                  onPressed: () => filter(cities),
                  icon: const Icon(Icons.tune_rounded, size: 19),
                  label: Text(
                    filters.filterCount > 0
                        ? 'Фильтры · ${filters.filterCount}'
                        : 'Фильтры',
                  ),
                ),
            ],
          ),
          if (!gear) ...[
            SizedBox(height: small ? 8 : 17),
            Row(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    controller: chips,
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final e in categories.entries)
                          Padding(
                            padding: const EdgeInsets.only(right: 9),
                            child: Builder(
                              builder: (ctx) {
                                final on = e.key == filters.role;
                                return OutlinedButton.icon(
                                  onPressed: () {
                                    change(filters.withRole(e.key));
                                    Scrollable.ensureVisible(
                                      ctx,
                                      alignmentPolicy:
                                          ScrollPositionAlignmentPolicy
                                              .keepVisibleAtEnd,
                                      duration: const Duration(
                                        milliseconds: 220,
                                      ),
                                    );
                                  },
                                  icon: Icon(e.value.$2, size: 18),
                                  label: Text(e.value.$1),
                                  style: OutlinedButton.styleFrom(
                                    minimumSize: Size(40, small ? 38 : 42),
                                    padding: EdgeInsets.symmetric(
                                      horizontal: small ? 13 : 17,
                                    ),
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                    backgroundColor: on
                                        ? colors.onSurface
                                        : colors.surface,
                                    foregroundColor: on
                                        ? colors.surface
                                        : colors.onSurface,
                                    side: BorderSide(
                                      color: on
                                          ? colors.onSurface
                                          : colors.outlineVariant,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                if (!small)
                  ListenableBuilder(
                    listenable: chips,
                    builder: (_, _) {
                      final end =
                          chips.hasClients &&
                          chips.position.hasContentDimensions &&
                          chips.position.extentAfter < 1;
                      return IconButton.outlined(
                        tooltip: end ? 'К началу категорий' : 'Ещё категории',
                        onPressed: () => chips.animateTo(
                          end
                              ? 0
                              : (chips.offset + 390).clamp(
                                  0.0,
                                  chips.position.maxScrollExtent,
                                ),
                          duration: const Duration(milliseconds: 320),
                          curve: Curves.easeOut,
                        ),
                        icon: Icon(
                          end ? Icons.arrow_back : Icons.arrow_forward,
                          size: 19,
                        ),
                      );
                    },
                  ),
              ],
            ),
          ],
          if (filters.filterCount > 0 || query.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                children: [
                  Text(
                    [
                      if (query.isNotEmpty) '«$query»',
                      ?filters.city,
                      ?filters.event,
                      if (filters.limit != null) 'до ${tenge(filters.limit!)}',
                      'Найдено ${results.length}',
                    ].join('  ·  '),
                  ),
                  TextButton(
                    onPressed: reset,
                    child: const Text('Сбросить всё'),
                  ),
                ],
              ),
            ),
          SizedBox(height: small ? 16 : 23),
          if (!gear && store.profilesFailed)
            TextButton(
              onPressed: store.refresh,
              child: const Text('Не удалось обновить анкеты. Повторить'),
            ),
          if (gear && store.status == CatalogStatus.loading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(15),
                child: CircularProgressIndicator(),
              ),
            )
          else if (gear && store.status == CatalogStatus.error)
            Center(
              child: Column(
                children: [
                  const Text(
                    'Не удалось загрузить оборудование. Проверьте подключение.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 15),
                  FilledButton(
                    onPressed: store.refresh,
                    child: const Text('Повторить'),
                  ),
                ],
              ),
            )
          else if (results.isEmpty)
            Center(
              child: Column(
                children: [
                  const Text(
                    'По этим условиям ничего не нашлось.',
                    textAlign: TextAlign.center,
                  ),
                  TextButton(
                    onPressed: reset,
                    child: const Text('Показать всех специалистов'),
                  ),
                ],
              ),
            ),
          ProductGrid(results),
          if (results.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 25),
              child: Center(
                child: TextButton.icon(
                  onPressed: () => scroll.animateTo(
                    0,
                    duration: const Duration(milliseconds: 450),
                    curve: Curves.easeOut,
                  ),
                  label: const Text('Наверх'),
                  icon: const Icon(Icons.arrow_upward_rounded),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
