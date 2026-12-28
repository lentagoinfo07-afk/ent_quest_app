import 'studio_language.dart';
import 'package:flutter/material.dart';
import '../data/publications.dart';
import 'studio_shell.dart';
import 'workspace.dart';

// Non-dialable numbers. Never merged with remote profiles.
const demoStudents = <Json>[
  {
    'name': 'Айдана Серікқызы Омарова',
    'phone': '+70000000001',
    'city': 'Алматы',
    'completed': 24,
  },
  {
    'name': 'Данияр Нурланов',
    'phone': '+70000000002',
    'city': 'Астана',
    'completed': 8,
  },
  {
    'name': 'Мадина Әлиева',
    'phone': '+70000000003',
    'city': 'Шымкент',
    'completed': 0,
  },
  {
    'name': 'Ерасыл Беков',
    'phone': '+70000000004',
    'city': 'Атырау',
    'completed': 3,
  },
  {
    'name': 'Аружан Сейітова',
    'phone': '+70000000005',
    'city': 'Қарағанды',
    'completed': 0,
  },
];

String _value(dynamic v) =>
    v == null || v.toString().trim().isEmpty ? '—' : v.toString().trim();
String _phone(Json s) {
  final v = _value(s['phone']);
  final d = v.replaceAll(RegExp(r'\D'), '');
  if (!RegExp(r'^[78]\d{10}$').hasMatch(d)) return v;
  return '+7 (${d.substring(1, 4)}) ${d.substring(4, 7)}-${d.substring(7, 9)}-${d.substring(9)}';
}

bool _matches(Json s, String query) {
  if (query.isEmpty) return true;
  final number = query.replaceAll(RegExp(r'[^0-9]'), '');
  if (number.length >= 3 && RegExp(r'^[\d+()\s-]+$').hasMatch(query)) {
    final normalized = number.length == 11 && number.startsWith('8')
        ? '7${number.substring(1)}'
        : number;
    return _phone(s).replaceAll(RegExp(r'\D'), '').contains(normalized);
  }
  final text = [
    s['name'],
    s['city'],
    s['phone'],
  ].whereType<Object>().join(' ').toLowerCase();
  return query.split(RegExp(r'\s+')).every(text.contains);
}

Widget _avatar(Json s) {
  final parts = _value(s['name']).split(RegExp(r'\s+'));
  return CircleAvatar(
    radius: 21,
    backgroundColor: soft,
    child: Text(
      [
        parts.first,
        if (parts.length > 1) parts.last,
      ].map((p) => p.characters.first).join().toUpperCase(),
      style: strong.copyWith(color: pine),
    ),
  );
}

void _profile(BuildContext context, Json s, bool demo) {
  showModalBottomSheet<void>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    backgroundColor: panel,
    showDragHandle: true,
    constraints: const BoxConstraints(maxWidth: 520),
    builder: (ctx) => SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
      child: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                _avatar(s),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    demo
                        ? context.tr('Демо-профиль', 'Демо профиль')
                        : context.tr(
                            'Профиль пользователя',
                            'Қолданушы профилі',
                          ),
                    style: heading,
                  ),
                ),
                IconButton(
                  tooltip: context.tr('Закрыть', 'Жабу'),
                  onPressed: () => Navigator.pop(ctx),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 14),
            for (final item in [
              (
                Icons.person_outline,
                context.tr('ФИО', 'Аты-жөні'),
                _value(s['name']),
              ),
              (Icons.phone_outlined, 'Телефон', _phone(s)),
              (
                Icons.location_on_outlined,
                context.tr('Город', 'Қала'),
                _value(s['city']),
              ),
              (
                Icons.school_outlined,
                context.tr('Класс', 'Сынып'),
                _value(s['grade']),
              ),
              (
                Icons.task_alt,
                context.tr('Пройдено уроков', 'Аяқталған сабақтар'),
                '${s["completed"] ?? 0}',
              ),
            ]) ...[
              const Divider(height: 1, color: line),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 13),
                child: Row(
                  children: [
                    Icon(item.$1, color: pine, size: 21),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item.$2, style: caption),
                          SelectableText(item.$3, style: strong),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (demo)
              Text(
                context.tr(
                  'Имя, телефон и прогресс вымышлены.',
                  'Аты-жөні, телефоны мен үлгерімі ойдан алынған.',
                ),
                style: caption,
              ),
          ],
        ),
      ),
    ),
  );
}

class Students extends StatefulWidget {
  const Students({super.key, required this.students, this.demo = false});
  final List<Json> students;
  final bool demo;
  @override
  State<Students> createState() => _StudentsState();
}

class _StudentsState extends State<Students> {
  String query = '';
  int filter = 0;
  bool byLessons = false;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final wide = box.maxWidth >= 790;
      final all = widget.students;
      bool active(Json s) => (s['completed'] ?? 0) > 0;
      final started = all.where(active).length;
      final matches =
          all
              .where(
                (s) =>
                    (filter == 0 || active(s) == (filter == 1)) &&
                    _matches(s, query),
              )
              .toList()
            ..sort(
              (a, b) => byLessons
                  ? (b['completed'] ?? 0).compareTo(a['completed'] ?? 0)
                  : _value(a['name']).compareTo(_value(b['name'])),
            );

      return CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Strip(
                  [
                    (
                      context.tr('Все', 'Барлығы'),
                      Icons.group_outlined,
                      all.length,
                    ),
                    (
                      context.tr('Начали', 'Бастағандар'),
                      Icons.play_circle_outline,
                      started,
                    ),
                    (
                      context.tr('Не начали', 'Бастамағандар'),
                      Icons.hourglass_empty_rounded,
                      all.length - started,
                    ),
                  ],
                  filter,
                  (i) => setState(() => filter = i),
                ),
                if (widget.demo)
                  Padding(
                    padding: EdgeInsets.only(top: 14),
                    child: Text(
                      context.tr(
                        'Демо · Все анкеты и номера вымышлены.',
                        'Демо · Профильдер мен телефон нөмірлері ойдан алынған.',
                      ),
                      style: caption,
                    ),
                  ),
                const SizedBox(height: 14),
                Finder(
                  context.tr(
                    'ФИО, телефон или город',
                    'Аты-жөні, телефоны немесе қаласы',
                  ),
                  (s) => setState(() => query = s),
                ),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        context.tr(
                          'Найдено · ${matches.length}',
                          'Табылды · ${matches.length}',
                        ),
                        style: caption,
                      ),
                    ),
                    TextButton.icon(
                      icon: const Icon(Icons.sort, size: 18),
                      label: Text(
                        byLessons
                            ? context.tr('По прогрессу', 'Үлгерімі бойынша')
                            : context.tr('По имени', 'Аты бойынша'),
                      ),
                      onPressed: () => setState(() => byLessons = !byLessons),
                    ),
                  ],
                ),
                if (matches.isEmpty)
                  EmptyPanel(
                    Icons.people_outline,
                    all.isEmpty
                        ? context.tr(
                            'Пока нет пользователей',
                            'Қолданушылар әзірге жоқ',
                          )
                        : context.tr('Совпадений нет', 'Сәйкестік жоқ'),
                    all.isEmpty
                        ? context.tr(
                            'Здесь появятся пользователи, заполнившие профиль.',
                            'Профилін толтырған қолданушылар осы жерде көрінеді.',
                          )
                        : context.tr(
                            'Измените запрос или фильтр.',
                            'Сұрауды немесе сүзгіні өзгертіңіз.',
                          ),
                  )
                else if (wide)
                  Padding(
                    padding: EdgeInsets.fromLTRB(18, 6, 18, 12),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 5,
                          child: Text(
                            context.tr('ФИО', 'Аты-жөні'),
                            style: caption,
                          ),
                        ),
                        Expanded(
                          flex: 3,
                          child: Text('Телефон', style: caption),
                        ),
                        Expanded(
                          flex: 2,
                          child: Text(
                            context.tr('Город', 'Қала'),
                            style: caption,
                          ),
                        ),

                        SizedBox(
                          width: 90,
                          child: Text(
                            context.tr('Пройдено', 'Аяқталды'),
                            style: caption,
                          ),
                        ),
                        SizedBox(width: 22),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          SliverList.builder(
            itemCount: matches.length,
            itemBuilder: (ctx, i) {
              final s = matches[i];
              final name = _value(s['name']);
              final count = s['completed'] ?? 0;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Material(
                  color: panel,
                  shape: RoundedRectangleBorder(
                    side: const BorderSide(color: line),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => _profile(ctx, s, widget.demo),
                    child: Padding(
                      padding: EdgeInsets.all(wide ? 18 : 14),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 5,
                            child: Row(
                              children: [
                                _avatar(s),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.only(right: 10),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(name, style: strong),
                                        if (!wide) ...[
                                          const SizedBox(height: 4),
                                          Text(
                                            _phone(s),
                                            style: strong.copyWith(
                                              color: pine,
                                              fontSize: 14,
                                            ),
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            "${_value(s['city'])} · ${context.tr("Уроков", "Сабақтар")} $count",
                                            style: caption,
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (wide) ...[
                            Expanded(
                              flex: 3,
                              child: Text(
                                _phone(s),
                                style: strong.copyWith(
                                  color: pine,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: Text(_value(s['city']), style: caption),
                              ),
                            ),

                            SizedBox(
                              width: 90,
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.task_alt,
                                    size: 16,
                                    color: active(s) ? pine : muted,
                                  ),
                                  const SizedBox(width: 6),
                                  Text('$count', style: strong),
                                ],
                              ),
                            ),
                          ],
                          const Icon(
                            Icons.chevron_right,
                            size: 22,
                            color: muted,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      );
    },
  );
}
