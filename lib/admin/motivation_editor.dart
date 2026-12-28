import 'package:flutter/material.dart';
import '../data/motivation.dart';
import '../widgets/motivation_card.dart';
import 'studio_language.dart';
import 'studio_shell.dart';

class MotivationEditor extends StatefulWidget {
  const MotivationEditor({super.key, required this.value, required this.save});
  final Motivation value;
  final Future<void> Function(Motivation value) save;

  @override
  State<MotivationEditor> createState() => _MotivationEditorState();
}

class _MotivationEditorState extends State<MotivationEditor> {
  static const names = {'kk': 'Қазақша', 'ru': 'Русский', 'en': 'English'};
  late final fields = {
    for (final code in names.keys)
      code: TextEditingController(text: widget.value.text(code)),
  };
  String? selected;
  bool saving = false, failed = false;

  @override
  void dispose() {
    for (final field in fields.values) {
      field.dispose();
    }
    super.dispose();
  }

  Future<void> publish() async {
    for (final item in fields.entries) {
      if (item.value.text.trim().isEmpty) {
        setState(() => selected = item.key);
        return;
      }
    }
    setState(() {
      saving = true;
      failed = false;
    });
    try {
      await widget.save(
        Motivation(
          fields['kk']!.text.trim(),
          fields['ru']!.text.trim(),
          fields['en']!.text.trim(),
        ),
      );
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (mounted) {
        setState(() {
          saving = false;
          failed = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = selected ?? context.studioLang;
    final field = fields[lang]!;
    return PopScope(
      canPop: !saving,
      child: AlertDialog(
        backgroundColor: panel,
        insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 22),
        title: Text(
          context.tr('Мотивация на главной', 'Басты беттегі мотивация'),
          style: heading,
        ),
        content: SizedBox(
          width: 460,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    for (final entry in names.entries)
                      ChoiceChip(
                        label: Text(entry.value),
                        showCheckmark: false,
                        selected: lang == entry.key,
                        selectedColor: selectedTone,
                        onSelected: saving
                            ? null
                            : (_) => setState(() => selected = entry.key),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  key: ValueKey(lang),
                  controller: field,
                  enabled: !saving,
                  minLines: 3,
                  maxLines: 6,
                  maxLength: Motivation.limit,
                  onChanged: (_) => setState(() => failed = false),
                  decoration: InputDecoration(
                    labelText: names[lang],
                    alignLabelWithHint: true,
                    border: const OutlineInputBorder(),
                    errorText: field.text.trim().isEmpty
                        ? context.tr('Введите текст', 'Мәтінді енгізіңіз')
                        : null,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  context.tr(
                    'При изменении текста пользователи этого языка получат уведомление.',
                    'Мәтін өзгерсе, осы тілді таңдағандарға хабарлама келеді.',
                  ),
                  style: const TextStyle(color: muted, fontSize: 13),
                ),
                const SizedBox(height: 8),
                MotivationCard(
                  text: field.text.trim(),
                  lang: lang,
                  color: const Color(0xffbf572b),
                ),
                if (failed)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(
                      context.tr(
                        'Не удалось сохранить. Проверьте связь и права редактора.',
                        'Сақтау мүмкін болмады. Байланыс пен редактор құқығын тексеріңіз.',
                      ),
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: saving ? null : () => Navigator.pop(context),
            child: Text(context.tr('Отмена', 'Бас тарту')),
          ),
          FilledButton(
            onPressed: saving ? null : publish,
            child: Text(
              saving
                  ? context.tr('Сохранение…', 'Сақталуда…')
                  : context.tr('Опубликовать', 'Жариялау'),
            ),
          ),
        ],
      ),
    );
  }
}
