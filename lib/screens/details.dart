import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/evently_store.dart';
import '../widgets/brand.dart';
import '../widgets/gallery.dart';
import '../widgets/products.dart';

void openDetails(BuildContext context, Product product) {
  Navigator.of(context)
      .push(MaterialPageRoute<void>(builder: (_) => Details(product)));
}

class Details extends StatelessWidget {
  const Details(this.product, {super.key});
  final Product product;
  @override
  Widget build(BuildContext context) {
    final p = product;
    final colors = Theme.of(context).colorScheme;
    final saved = context.select<EventlyStore, bool>((s) => s.contains(p.id));
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final image = ClipRRect(
      borderRadius: BorderRadius.circular(23),
      child: AspectRatio(aspectRatio: wide ? 1.03 : 1.36, child: Gallery(p)),
    );
    final info = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          children: [
            Text(
              p.isService ? p.title : 'Оборудование',
              style: TextStyle(
                color: colors.primary,
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),
            if (p.rating != null) Rating(p.rating!),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          p.isService ? p.name : p.title,
          style: heading.copyWith(fontSize: wide ? 38 : 29),
        ),
        if (p.isService) ...[
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(
                Icons.location_on_outlined,
                size: 18,
                color: colors.onSurfaceVariant,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  '${p.city}  ·  Опыт ${p.experience}',
                  style: TextStyle(color: colors.onSurfaceVariant),
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 21),
        Text(p.description, style: const TextStyle(fontSize: 16, height: 1.52)),
        if (p.isService) ...[
          const SizedBox(height: 19),
          Wrap(
            spacing: 7,
            runSpacing: 8,
            children: [
              for (final label
                  in p.events.split(',').where((e) => e.trim().isNotEmpty))
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Text(
                    label.trim(),
                    style: const TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 13,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),
          if (p.contact.isNotEmpty) ...[
            const Text('Контакт для связи', style: subhead),
            SelectableText(
              p.contact,
              style: TextStyle(color: colors.primary, fontSize: 17),
            ),
          ] else
            Text(
              'Пример анкеты. Можно составить запрос для похожего специалиста.',
              style: TextStyle(color: colors.onSurfaceVariant, fontSize: 13),
            ),
        ],
        const Divider(height: 34),
        Text(
          '${p.isService ? "от " : ""}${p.formattedPrice}',
          style: heading.copyWith(fontSize: 25),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () => context.read<EventlyStore>().toggleSaved(p),
            icon: Icon(
              saved ? Icons.favorite_rounded : Icons.favorite_border_rounded,
            ),
            label: Text(
              saved ? 'Убрать из подборки' : 'Добавить в подборку',
              textAlign: TextAlign.center,
            ),
          ),
        ),
        if (p.isService) ...[
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => showDialog<void>(
                context: context,
                builder: (_) => Enquiry(p),
              ),
              icon: const Icon(Icons.chat_bubble_outline_rounded, size: 18),
              label: const Text('Составить запрос'),
            ),
          ),
        ],
      ],
    );
    return Scaffold(
      appBar: AppBar(title: const Wordmark()),
      body: SafeArea(
        child: CenterColumn(
          width: 1130,
          child: ListView(
            padding: EdgeInsets.symmetric(
              horizontal: wide ? 38 : 16,
              vertical: wide ? 32 : 14,
            ),
            children: [
              if (wide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: image),
                    const SizedBox(width: 44),
                    Expanded(child: info),
                  ],
                )
              else ...[
                image,
                const SizedBox(height: 19),
                info,
              ],
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class Enquiry extends StatefulWidget {
  const Enquiry(this.person, {super.key});
  final Product person;
  @override
  State<Enquiry> createState() => _EnquiryState();
}

class _EnquiryState extends State<Enquiry> {
  String occasion = '', guests = '';
  DateTime? date;
  @override
  Widget build(BuildContext context) {
    final p = widget.person;
    final when = date == null
        ? ''
        : MaterialLocalizations.of(context).formatMediumDate(date!);
    final message =
        'Здравствуйте! Ищу специалиста на мероприятие в городе ${p.city}. Услуга — ${p.title.toLowerCase()}.'
        '${occasion.trim().isEmpty ? "" : " Формат — ${occasion.trim()}."}${when.isEmpty ? "" : " Дата — $when."}'
        '${guests.isEmpty ? "" : " Гостей — $guests."} Подскажите, пожалуйста, свободны ли вы и что входит в стоимость?';
    return AlertDialog(
      scrollable: true,
      title: const Text('Запрос специалисту'),
      content: SizedBox(
        width: 410,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              onChanged: (s) => setState(() => occasion = s),
              maxLength: 65,
              decoration: const InputDecoration(
                labelText: 'Мероприятие',
                counterText: '',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              onChanged: (s) => setState(() => guests = s),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              maxLength: 5,
              decoration: const InputDecoration(
                labelText: 'Сколько гостей',
                counterText: '',
              ),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              icon: const Icon(Icons.calendar_today_outlined, size: 18),
              label: Text(when.isEmpty ? 'Выбрать дату' : when),
              onPressed: () async {
                final now = DateTime.now();
                final day = await showDatePicker(
                  context: context,
                  initialDate: date ?? now,
                  firstDate: DateUtils.dateOnly(now),
                  lastDate: DateTime(now.year + 4),
                );
                if (mounted && day != null) setState(() => date = day);
              },
            ),
            const SizedBox(height: 15),
            SelectableText(message, style: const TextStyle(height: 1.45)),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Закрыть'),
        ),
        FilledButton(
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: message));
            if (context.mounted) {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Текст скопирован. Вставьте его в чат со специалистом.',
                  ),
                ),
              );
            }
          },
          child: const Text('Скопировать'),
        ),
      ],
    );
  }
}
