import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _key = 'qadam.studio.language';

class StudioLanguage extends StatefulWidget {
  const StudioLanguage({super.key, required this.child});
  final Widget child;
  @override
  State<StudioLanguage> createState() => _StudioLanguageState();
}

class _StudioLanguageState extends State<StudioLanguage> {
  String lang = 'ru';
  bool chosen = false;
  @override
  void initState() {
    super.initState();
    restore();
  }

  Future<void> restore() async {
    try {
      final saved = await SharedPreferencesAsync().getString(_key);
      if (mounted && !chosen && saved == 'kk') setState(() => lang = 'kk');
    } catch (_) {
      /* Storage may be disabled by the browser. */
    }
  }

  Future<void> select(String value) async {
    chosen = true;
    setState(() => lang = value);
    try {
      await SharedPreferencesAsync().setString(_key, value);
    } catch (_) {
      /* Keep the in-memory selection. */
    }
  }

  @override
  Widget build(BuildContext context) =>
      _LanguageScope(lang: lang, select: select, child: widget.child);
}

class _LanguageScope extends InheritedWidget {
  const _LanguageScope({
    required this.lang,
    required this.select,
    required super.child,
  });
  final String lang;
  final ValueChanged<String> select;
  @override
  bool updateShouldNotify(_LanguageScope oldWidget) => lang != oldWidget.lang;
}

extension StudioStrings on BuildContext {
  String get studioLang =>
      dependOnInheritedWidgetOfExactType<_LanguageScope>()?.lang ?? 'ru';
  String tr(String ru, String kk) => studioLang == 'kk' ? kk : ru;
}

class StudioLanguageButton extends StatelessWidget {
  const StudioLanguageButton({super.key});
  @override
  Widget build(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<_LanguageScope>();
    if (scope == null) return const SizedBox.shrink();
    final narrow = MediaQuery.sizeOf(context).width < 1150;
    return PopupMenuButton<String>(
      initialValue: scope.lang,
      tooltip: context.tr('Язык', 'Тіл'),
      onSelected: scope.select,
      position: PopupMenuPosition.under,
      itemBuilder: (_) => [
        for (final code in ['kk', 'ru'])
          CheckedPopupMenuItem(
            value: code,
            checked: scope.lang == code,
            child: Text(code == 'kk' ? 'Қазақша' : 'Русский'),
          ),
      ],
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: narrow ? 8 : 13, vertical: 9),
        decoration: BoxDecoration(
          color: const Color(0xfff8f9ff),
          border: Border.all(color: const Color(0xffe1e3fb)),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.language_rounded,
              size: 18,
              color: Color(0xff414bff),
            ),
            const SizedBox(width: 6),
            Text(
              narrow
                  ? context.tr('РУС', 'ҚАЗ')
                  : context.tr('Русский', 'Қазақша'),
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
            const Icon(Icons.expand_more, size: 16),
          ],
        ),
      ),
    );
  }
}
