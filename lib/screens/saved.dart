import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/selection.dart';
import '../providers/evently_store.dart';
import '../widgets/brand.dart';
import '../widgets/products.dart';

class Saved extends StatelessWidget {
  const Saved({required this.onOpen, super.key});
  final VoidCallback onOpen;
  @override
  Widget build(BuildContext context) {
    final items = context.watch<EventlyStore>().saved;
    final estimate = Estimate(items);
    final colors = Theme.of(context).colorScheme;
    final inset = gutter(MediaQuery.sizeOf(context).width);
    return ListView(
      padding: EdgeInsets.fromLTRB(inset, 20, inset, 32),
      children: [
        const Text('Моя подборка', style: heading),
        const SizedBox(height: 20),
        if (items.isEmpty) ...[
          const SizedBox(height: 30),
          const Icon(Icons.favorite_border_rounded, color: violet, size: 62),
          const SizedBox(height: 16),
          const Text(
            'Кого пригласим?',
            textAlign: TextAlign.center,
            style: subhead,
          ),
          const SizedBox(height: 10),
          const Text(
            'Нажимайте на сердце в каталоге, чтобы собрать команду и посчитать бюджет.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 22),
          Center(
            child: FilledButton(
              onPressed: onOpen,
              child: const Text('Открыть каталог'),
            ),
          ),
        ] else ...[
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: colors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              runSpacing: 16,
              spacing: 16,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Примерный бюджет'),
                    const SizedBox(height: 5),
                    Text(
                      estimate.total,
                      style: heading.copyWith(
                        fontSize: 25,
                        color: colors.primary,
                      ),
                    ),
                  ],
                ),
                FilledButton.icon(
                  onPressed: () async {
                    await Clipboard.setData(
                      ClipboardData(text: estimate.summary),
                    );
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Смета скопирована')),
                      );
                    }
                  },
                  icon: const Icon(Icons.copy_rounded, size: 19),
                  label: const Text('Скопировать смету'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          ProductGrid(items),
        ],
      ],
    );
  }
}
