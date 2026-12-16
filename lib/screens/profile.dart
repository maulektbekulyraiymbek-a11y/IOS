import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/services.dart';
import '../models/product.dart';
import '../providers/evently_store.dart';
import '../services/profile_api.dart';

class ProfileForm extends StatefulWidget {
  const ProfileForm({super.key});
  @override
  State<ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends State<ProfileForm> {
  final form = GlobalKey<FormState>();
  late final Product? previous = context.read<EventlyStore>().mine;
  final roles = {for (final p in services) p.title: p}.values;
  late Product role = roles.firstWhere(
    (s) => s.title == previous?.title,
    orElse: () => roles.first,
  );
  final fields = <String, String>{};
  bool busy = false;
  Widget field(
    String label,
    String? initial,
    int limit, {
    int? max,
    int lines = 1,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextFormField(
      initialValue: initial,
      maxLength: limit,
      minLines: lines,
      maxLines: lines,
      keyboardType: max != null ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(
        labelText: label,
        counterText: '',
        border: const OutlineInputBorder(),
      ),
      validator: (v) {
        final t = v?.trim() ?? '';
        if (t.isEmpty) return 'Заполните поле';
        if (max != null &&
            (!RegExp(r'^\d+$').hasMatch(t) || int.parse(t) > max)) {
          return 'Введите число от 0 до $max';
        }
        return null;
      },
      onSaved: (v) => fields[label] = v!.trim(),
    ),
  );
  Future<void> submit({bool delete = false}) async {
    if (!delete) {
      if (!form.currentState!.validate()) return;
      form.currentState!.save();
    } else {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Удалить анкету?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Отмена'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Удалить'),
            ),
          ],
        ),
      );
      if (ok != true || !mounted) return;
    }
    setState(() => busy = true);
    final store = context.read<EventlyStore>();
    final item = delete
        ? null
        : Product(
            previous?.id ?? 9000,
            role.title,
            fields['О себе и услугах']!,
            double.parse(fields['Цена, ₸']!),
            role.image,
            name: fields['Имя']!,
            city: fields['Город']!,
            events: fields['Форматы мероприятий']!,
            years: int.parse(fields['Опыт, лет']!),
            contact: fields['Контакт для связи']!,
          );
    try {
      await store.updateProfile(item);
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (!mounted) return;
      setState(() => busy = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Не удалось обновить анкету. Проверьте подключение и хранилище.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Анкета специалиста')),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 580),
          child: Form(
            key: form,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  ProfileApi.enabled
                      ? 'Заказчики увидят все поля, включая контакт. Изменить или удалить анкету можно с этого устройства.'
                      : 'Анкета будет видна только на этом устройстве.',
                ),
                const SizedBox(height: 20),
                DropdownButtonFormField<Product>(
                  initialValue: role,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Специальность',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    for (final p in roles)
                      DropdownMenuItem(value: p, child: Text(p.title)),
                  ],
                  onChanged: (v) => setState(() => role = v!),
                ),
                const SizedBox(height: 14),
                field('Имя', previous?.name, 60),
                field('Город', previous?.city, 45),
                field('Опыт, лет', previous?.years.toString(), 2, max: 80),
                field('Форматы мероприятий', previous?.events, 160, lines: 2),
                field('О себе и услугах', previous?.description, 600, lines: 4),
                field(
                  'Цена, ₸',
                  previous?.price.toInt().toString(),
                  9,
                  max: 100000000,
                ),
                field('Контакт для связи', previous?.contact, 90),
                FilledButton(
                  onPressed: busy ? null : () => submit(),
                  child: Text(
                    ProfileApi.enabled
                        ? 'Опубликовать анкету'
                        : 'Сохранить анкету',
                  ),
                ),
                if (previous != null)
                  TextButton(
                    onPressed: busy ? null : () => submit(delete: true),
                    child: const Text('Удалить анкету'),
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
