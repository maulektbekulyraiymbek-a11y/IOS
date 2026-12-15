import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/evently_store.dart';
import '../widgets/products.dart';
import '../models/product.dart';

class Catalog extends StatefulWidget {
  const Catalog({super.key});
  @override
  State<Catalog> createState() => _CatalogState();
}

class _CatalogState extends State<Catalog> {
  final input = TextEditingController();
  Timer? timer;
  String query = '';
  ProductKind? kind;
  bool byRating = false;
  @override
  void dispose() {
    timer?.cancel();
    input.dispose();
    super.dispose();
  }

  void search(String value) {
    timer?.cancel();
    timer = Timer(const Duration(milliseconds: 300), () {
      setState(() => query = value.trim());
    });
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<EventlyStore>();
    final results = store.catalog
        .where((p) => (kind == null || kind == p.kind) && p.matches(query))
        .toList();
    if (byRating) {
      results.sort((a, b) => (b.rating ?? 0).compareTo(a.rating ?? 0));
    }
    final showNetwork = kind != ProductKind.service;
    final compact = MediaQuery.sizeOf(context).width < 650;
    final colors = Theme.of(context).colorScheme;
    Widget filter(String label, ProductKind? value, IconData icon) =>
        ChoiceChip(
          avatar: Icon(
            icon,
            size: 17,
            color: kind == value ? lime : colors.onSurface,
          ),
          label: Text(label),
          selected: kind == value,
          onSelected: (_) => setState(() => kind = value),
          showCheckmark: false,
          selectedColor: ink,
          backgroundColor: colors.surface,
          side: BorderSide.none,
          labelStyle: TextStyle(
            color: kind == value ? Colors.white : colors.onSurface,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
          shape: const StadiumBorder(),
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 10),
        );
    return RefreshIndicator(
      onRefresh: store.refresh,
      child: ListView(
        key: const PageStorageKey('catalog'),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Stack(
              children: [
                Positioned.fill(
                  child: Image.asset(
                    'assets/cover.jpg',
                    fit: BoxFit.cover,
                    alignment: const Alignment(0, -.3),
                  ),
                ),
                const Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Color(0xf3131b13),
                          Color(0xb51a1a18),
                          Color(0x10162012),
                        ],
                        stops: [0, .47, 1],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.all(compact ? 20 : 38),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text.rich(
                        TextSpan(
                          text: 'Соберите ',
                          children: const [
                            TextSpan(
                              text: 'своё событие',
                              style: TextStyle(color: lime),
                            ),
                          ],
                        ),
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          fontSize: compact ? 30 : 45,
                          height: 1.04,
                          letterSpacing: -1.35,
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Специалисты и оборудование для вашего мероприятия',
                        style: TextStyle(color: Colors.white, fontSize: 15),
                      ),
                      SizedBox(height: compact ? 20 : 30),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 510),
                        child: TextField(
                          controller: input,
                          onChanged: search,
                          style: const TextStyle(color: ink, fontSize: 15),
                          cursorColor: ink,
                          decoration: InputDecoration(
                            hintText: 'Поиск по каталогу',
                            hintStyle: const TextStyle(
                              color: Color(0xff656862),
                            ),
                            filled: true,
                            fillColor: Colors.white,
                            prefixIcon: const Icon(
                              Icons.search_rounded,
                              color: ink,
                            ),
                            border: OutlineInputBorder(
                              borderSide: BorderSide.none,
                              borderRadius: BorderRadius.circular(15),
                            ),
                            suffixIcon: ValueListenableBuilder(
                              valueListenable: input,
                              builder: (_, value, _) => value.text.isEmpty
                                  ? const SizedBox.shrink()
                                  : IconButton(
                                      tooltip: 'Очистить',
                                      icon: const Icon(Icons.close, color: ink),
                                      onPressed: () {
                                        timer?.cancel();
                                        input.clear();
                                        setState(() => query = '');
                                      },
                                    ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              const Expanded(child: Text('Каталог', style: heading)),
              IconButton(
                tooltip: 'По рейтингу',
                isSelected: byRating,
                onPressed: () => setState(() => byRating = !byRating),
                icon: const Icon(Icons.star_border_rounded),
                selectedIcon: const Icon(
                  Icons.star_rounded,
                  color: Colors.amber,
                ),
              ),
              IconButton(
                tooltip: 'Обновить',
                onPressed: store.refresh,
                icon: const Icon(Icons.refresh_rounded),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 7,
            children: [
              filter('Всё', null, Icons.grid_view_rounded),
              filter('Услуги', ProductKind.service, Icons.groups_outlined),
              filter(
                'Оборудование',
                ProductKind.equipment,
                Icons.videocam_outlined,
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (store.profilesFailed && kind != ProductKind.equipment)
            const Text('Анкеты недоступны. Потяните вниз для обновления.'),
          if (showNetwork && store.status == CatalogStatus.loading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(14),
                child: CircularProgressIndicator(),
              ),
            ),
          if (showNetwork && store.status == CatalogStatus.error)
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Text(
                  'Не удалось обновить оборудование. Проверьте подключение.',
                ),
                TextButton(
                  onPressed: store.refresh,
                  child: const Text('Повторить'),
                ),
              ],
            ),
          if (results.isEmpty &&
              (!showNetwork || store.status == CatalogStatus.success))
            const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text('Ничего не найдено.'),
              ),
            ),
          ProductGrid(results),
        ],
      ),
    );
  }
}
