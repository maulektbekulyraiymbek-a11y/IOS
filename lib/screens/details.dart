import '../widgets/gallery.dart';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/evently_store.dart';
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
    final saved = context.select<EventlyStore, bool>((s) => s.contains(p.id));
    return Scaffold(
      appBar: AppBar(title: const Text('Карточка')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 730),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: AspectRatio(aspectRatio: 1.75, child: Gallery(p)),
                ),
                const SizedBox(height: 22),
                Wrap(
                  spacing: 12,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      p.isService ? 'УСЛУГА' : 'ОБОРУДОВАНИЕ',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (p.rating != null) ...[
                      const Icon(Icons.star_rounded, color: Colors.amber),
                      Text('${p.rating}'),
                    ],
                  ],
                ),
                const SizedBox(height: 8),
                Text(p.title, style: heading),
                Text(
                  p.formattedPrice,
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Divider(height: 36),
                if (p.isService) ...[
                  Text(
                    p.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                  ),
                  Text('${p.city}   •   Опыт работы — ${p.years} г.'),
                  const SizedBox(height: 12),
                  Text(
                    p.events,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                ],
                Text(
                  p.description,
                  style: const TextStyle(fontSize: 16, height: 1.5),
                ),
                const SizedBox(height: 18),
                if (p.contact.isNotEmpty) ...[
                  const Text(
                    'Контакт для связи',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  SelectableText(
                    p.contact,
                    style: const TextStyle(fontSize: 18),
                  ),
                ] else
                  const Text(
                    'Демонстрационный пример для планирования мероприятия.',
                    style: TextStyle(fontSize: 13),
                  ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Align(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 700),
              child: FilledButton.icon(
                icon: Icon(
                  saved
                      ? Icons.bookmark_remove_outlined
                      : Icons.bookmark_add_outlined,
                ),
                onPressed: () => context.read<EventlyStore>().toggleSaved(p),
                label: Text(
                  saved ? 'Убрать из подборки' : 'Добавить в подборку',
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
