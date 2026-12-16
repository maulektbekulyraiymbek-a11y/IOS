import 'package:material_ui/material_ui.dart';

import '../models/selection.dart';
import 'brand.dart';

const orders = {
  CatalogOrder.recommended: 'Рекомендуем',
  CatalogOrder.rating: 'По рейтингу',
  CatalogOrder.lowPrice: 'Сначала дешевле',
  CatalogOrder.experience: 'По опыту',
};

class Filters extends StatefulWidget {
  const Filters(this.selection, this.cities, {super.key});
  final Selection selection;
  final List<String> cities;
  @override
  State<Filters> createState() => _FiltersState();
}

class _FiltersState extends State<Filters> {
  late String? city = widget.selection.city, event = widget.selection.event;
  late int? limit = widget.selection.limit;
  late CatalogOrder order = widget.selection.order;
  @override
  Widget build(BuildContext context) {
    Widget options<T>(
      String title,
      List<T> values,
      T? selected,
      ValueChanged<T?> change,
      String Function(T) name,
    ) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 19),
        Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 7,
          children: [
            for (final item in values)
              ChoiceChip(
                label: Text(name(item)),
                selected: item == selected,
                onSelected: (yes) => setState(() => change(yes ? item : null)),
                showCheckmark: false,
                shape: const StadiumBorder(),
              ),
          ],
        ),
      ],
    );
    return SingleChildScrollView(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(child: Text('Фильтры', style: heading)),
              IconButton(
                tooltip: 'Закрыть',
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          if (!widget.selection.equipment) ...[
            options<String>(
              'Город',
              widget.cities,
              city,
              (v) => city = v,
              (v) => v,
            ),
            options<String>(
              'Мероприятие',
              [
                'Свадьбы',
                'Дни рождения',
                'Корпоративы',
                'Форумы',
                'Вечеринки',
                'Выставки',
                'Презентации',
                'Банкеты',
              ],
              event,
              (v) => event = v,
              (v) => v,
            ),
            options<int>(
              'Бюджет на специалиста',
              [35000, 60000, 90000, 120000, 180000],
              limit,
              (v) => limit = v,
              (v) => 'до ${tenge(v)}',
            ),
          ],
          options<CatalogOrder>(
            'Сортировка',
            orders.keys
                .where(
                  (k) =>
                      !widget.selection.equipment ||
                      k != CatalogOrder.experience,
                )
                .toList(),
            order,
            (v) => order = v ?? CatalogOrder.recommended,
            (v) => orders[v]!,
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () => Navigator.pop(
              context,
              Selection(
                role: widget.selection.role,
                city: city,
                limit: limit,
                event: event,
                order: order,
              ),
            ),
            child: const Text('Показать результаты'),
          ),
          TextButton(
            onPressed: () =>
                Navigator.pop(context, Selection(role: widget.selection.role)),
            child: const Text('Сбросить фильтры'),
          ),
        ],
      ),
    );
  }
}

class EventSearch extends StatelessWidget {
  const EventSearch({
    required this.controller,
    required this.search,
    required this.submit,
    required this.cities,
    required this.selection,
    required this.change,
    super.key,
  });
  final TextEditingController controller;
  final ValueChanged<String> search;
  final VoidCallback submit;
  final List<String> cities;
  final Selection selection;
  final ValueChanged<Selection> change;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final phone = c.maxWidth < 460;
      final tiny = c.maxWidth < 277;
      return Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(phone ? 15 : 18),
        ),
        child: Row(
          children: [
            if (!tiny) ...[
              SizedBox(width: phone ? 5 : 12),
              Icon(Icons.search_rounded, size: phone ? 21 : 24, color: ink),
            ],
            Expanded(
              child: TextField(
                controller: controller,
                onChanged: search,
                onSubmitted: (_) => submit(),
                textInputAction: TextInputAction.search,
                cursorColor: violet,
                style: const TextStyle(color: ink, fontSize: 15),
                decoration: InputDecoration(
                  hintText: phone ? 'Кого ищем?' : 'Имя или профессия',
                  hintStyle: TextStyle(
                    color: const Color(0xff777484),
                    fontSize: phone ? 14 : 15,
                  ),
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 10,
                  ),
                  border: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  filled: false,
                ),
              ),
            ),
            ValueListenableBuilder(
              valueListenable: controller,
              builder: (_, value, _) => value.text.isEmpty
                  ? const SizedBox.shrink()
                  : IconButton(
                      tooltip: 'Очистить',
                      onPressed: () {
                        controller.clear();
                        search('');
                      },
                      icon: const Icon(Icons.close, size: 19, color: ink),
                    ),
            ),
            if (!selection.equipment) ...[
              Container(width: 1, height: 24, color: const Color(0xffe2dfeb)),
              PopupMenuButton<String>(
                tooltip: 'Выбрать город',
                onSelected: (city) =>
                    change(selection.withCity(city.isEmpty ? null : city)),
                itemBuilder: (_) => [
                  for (final v in ['', ...cities])
                    CheckedPopupMenuItem(
                      value: v,
                      checked: (selection.city ?? '') == v,
                      child: Text(v.isEmpty ? 'Все города' : v),
                    ),
                ],
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: phone ? 9 : 15,
                    vertical: 11,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        color: selection.city == null ? ink : violet,
                        size: 20,
                      ),
                      if (!phone) ...[
                        const SizedBox(width: 4),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 104),
                          child: Text(
                            selection.city ?? 'Все города',
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                            style: const TextStyle(
                              fontWeight: FontWeight.w500,
                              color: ink,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.keyboard_arrow_down,
                          color: ink,
                          size: 18,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
            IconButton.filled(
              tooltip: 'Найти',
              style: IconButton.styleFrom(
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                minimumSize: Size.square(phone ? 40 : 46),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                backgroundColor: sun,
                foregroundColor: ink,
              ),
              onPressed: submit,
              icon: const Icon(Icons.arrow_forward_rounded),
            ),
          ],
        ),
      );
    },
  );
}
