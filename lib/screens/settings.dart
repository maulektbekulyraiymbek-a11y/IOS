import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/evently_store.dart';
import '../widgets/brand.dart';

class Settings extends StatefulWidget {
  const Settings({super.key});
  @override
  State<Settings> createState() => _SettingsState();
}

class _SettingsState extends State<Settings> {
  final controller = TextEditingController();
  bool busy = true, failed = false;
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      final note = await context.read<EventlyStore>().storage.readNote();
      if (mounted) controller.text = note ?? '';
      failed = false;
    } catch (_) {
      failed = true;
    }
    if (mounted) setState(() => busy = false);
  }

  Future<void> save() async {
    setState(() => busy = true);
    var result = controller.text.trim().isEmpty
        ? 'Заметка удалена'
        : 'Заметка сохранена';
    try {
      await context.read<EventlyStore>().storage.writeNote(controller.text);
    } catch (_) {
      result = 'Не удалось сохранить заметку. Попробуйте ещё раз.';
    }
    if (!mounted) return;
    setState(() => busy = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result)));
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = context.select<EventlyStore, bool>((s) => s.dark);
    return CenterColumn(
      width: 650,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Настройки', style: heading),
          const SizedBox(height: 20),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Тёмная тема'),
            value: dark,
            onChanged: context.read<EventlyStore>().setDark,
          ),
          const Divider(height: 32),
          const Text(
            'Личная заметка',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 7),
          const Text(
            'Сохраняется на этом устройстве. Можно записать пожелания к программе или уточнения для команды.',
          ),
          const SizedBox(height: 16),
          if (failed)
            TextButton(
              onPressed: load,
              child: const Text('Не удалось прочитать заметку. Повторить'),
            )
          else ...[
            TextField(
              controller: controller,
              enabled: !busy,
              minLines: 3,
              maxLines: 6,
              maxLength: 600,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'Что важно учесть при подготовке?',
              ),
            ),
            FilledButton(
              onPressed: busy ? null : save,
              child: const Text('Сохранить заметку'),
            ),
          ],
        ],
      ),
    );
  }
}
