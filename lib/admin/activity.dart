import 'studio_language.dart';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../data/publications.dart';
import 'studio_shell.dart';
import 'charts.dart';
import 'landscape.dart';

const _small = TextStyle(
  color: muted,
  fontSize: 12.5,
  fontWeight: FontWeight.w500,
);

const _keys = ['answers', 'participants', 'registrations'];

class ActivityBoard extends StatefulWidget {
  const ActivityBoard({
    super.key,
    required this.rows,
    required this.users,
    required this.lessons,
    required this.subjects,
    required this.announce,
    required this.refresh,
    required this.analytics,
    required this.open,
    required this.people,
    required this.drafts,
    this.onDrafts,
    this.create,
    required this.students,
  });
  final List<Json>? rows;
  final int users, lessons, drafts;
  final List<Json> students;
  final VoidCallback? create;
  final List<SubjectStats> subjects;
  final VoidCallback announce;
  final VoidCallback? refresh, analytics, people, onDrafts;
  final ValueChanged<String> open;
  @override
  State<ActivityBoard> createState() => _ActivityBoardState();
}

class _ActivityBoardState extends State<ActivityBoard> {
  int days = 7, metric = 0;
  int? cursor;
  late final demo = List<Json>.generate(30, (i) {
    final date = DateTime.now()
        .toUtc()
        .add(const Duration(hours: 5))
        .subtract(Duration(days: 29 - i));
    const answers = [
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      8,
      11,
      7,
      14,
      12,
      18,
      13,
      17,
      9,
      13,
      21,
      24,
      38,
      18,
      11,
      16,
      28,
      21,
      33,
    ];
    return {
      'day': date.toIso8601String().split('T').first,
      'answers': answers[i],
      'participants': i < 11
          ? 0
          : i < 17
          ? 1
          : i < 21
          ? 2
          : const [3, 2, 3, 2, 4, 3, 4, 3, 4][i - 21],
      'registrations': [11, 17, 21, 25, 27].contains(i) ? 1 : 0,
    };
  });
  Widget switcher(List<String> labels, int current, ValueChanged<int> choose) =>
      Container(
        decoration: BoxDecoration(
          color: baseColor,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: line),
        ),
        padding: const EdgeInsets.all(3),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (i, label) in labels.indexed)
              Material(
                borderRadius: BorderRadius.circular(7),
                color: current == i ? panel : Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(7),
                  onTap: () => setState(() {
                    choose(i);
                    cursor = null;
                  }),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 8,
                    ),
                    child: Text(
                      label,
                      style: _small.copyWith(
                        color: current == i ? pine : muted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
  @override
  Widget build(BuildContext context) {
    final metricNames = [
      context.tr('Ответы', 'Жауаптар'),
      context.tr('Участники', 'Қатысушылар'),
      context.tr('Регистрации', 'Тіркелулер'),
    ];
    final data = Publications.local ? demo : widget.rows ?? <Json>[];
    final rows = data.skip(math.max(0, data.length - days)).toList();
    List<int> series(int i) => [
      for (final r in rows) (r[_keys[i]] as num).toInt(),
    ];
    int sum(int i) => series(i).fold(0, (a, b) => a + b);
    final values = series(metric);
    final peak = math.max(4, values.fold<int>(0, math.max));
    final step = (peak / 4).ceil();
    final total = widget.subjects.fold<int>(0, (n, s) => n + s.count);
    String date(int i) {
      final d = DateTime.parse(rows[i]['day']);
      return context.tr(
        '${d.day} ${const ["янв", "фев", "мар", "апр", "мая", "июн", "июл", "авг", "сен", "окт", "ноя", "дек"][d.month - 1]}',
        '${d.day} ${const ["қаң", "ақп", "нау", "сәу", "мам", "мау", "шіл", "там", "қыр", "қаз", "қар", "жел"][d.month - 1]}',
      );
    }

    final rank = [...widget.students]
      ..sort(
        (a, b) => (b['completed'] as num? ?? 0).compareTo(
          a['completed'] as num? ?? 0,
        ),
      );
    final started = rank.where((s) => (s['completed'] as num? ?? 0) > 0).length;
    final completed = rank.fold<int>(
      0,
      (sum, s) => sum + (s['completed'] as num? ?? 0).toInt(),
    );
    const bold = TextStyle(
      color: ink,
      fontWeight: FontWeight.w700,
      fontSize: 14,
    );
    Widget label(String text) => Text(
      text,
      style: bold.copyWith(
        letterSpacing: .25,
        fontSize: 13.5,
        fontWeight: FontWeight.w800,
      ),
    );
    Widget arrow(VoidCallback? action, {bool dark = false}) => InkWell(
      onTap: action,
      borderRadius: BorderRadius.circular(20),
      child: CircleAvatar(
        radius: 13,
        backgroundColor: dark ? ink : baseColor,
        child: Icon(
          Icons.north_east_rounded,
          color: dark ? panel : ink,
          size: 15,
        ),
      ),
    );
    Widget box(
      Widget child, {
      Color color = panel,
      double padding = 17,
      double radius = 22,
      bool border = false,
    }) => Container(
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        border: border ? Border.all(color: line) : null,
      ),
      child: child,
    );
    Widget action(String text, IconData icon, VoidCallback? onTap, bool dark) =>
        Material(
          color: dark ? ink : panel,
          borderRadius: BorderRadius.circular(18),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 25, color: dark ? panel : pine),
                  const SizedBox(height: 9),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      text,
                      style: bold.copyWith(
                        fontWeight: FontWeight.w500,
                        fontSize: 12.5,
                        color: dark ? panel : ink,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
    final actions = [
      action(
        context.tr('Создать урок', 'Сабақ құру'),
        Icons.post_add_rounded,
        widget.create ?? () => widget.open('history'),
        true,
      ),
      action(
        'Каталог',
        Icons.menu_book_outlined,
        () => widget.open('history'),
        false,
      ),
      action(
        context.tr('Аналитика', 'Талдау'),
        Icons.insert_chart_outlined_rounded,
        widget.analytics,
        false,
      ),
      action(
        context.tr('Черновики', 'Жобалар'),
        Icons.folder_copy_outlined,
        widget.onDrafts,
        false,
      ),
      action(
        context.tr('Объявление', 'Хабарландыру'),
        Icons.campaign_outlined,
        widget.announce,
        false,
      ),
      action(
        context.tr('Пользователи', 'Қолданушылар'),
        Icons.people_outline_rounded,
        widget.people,
        false,
      ),
    ];
    Widget stat(String name, String value, IconData icon, String sub) => box(
      Stack(
        children: [
          Positioned(
            top: 0,
            right: 0,
            child: Icon(icon, color: pine.withValues(alpha: .21), size: 34),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  name,
                  style: bold.copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  value,
                  style: bold.copyWith(
                    fontSize: 26,
                    letterSpacing: -1,
                    height: 1.25,
                  ),
                ),
              ),
              const Spacer(),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  sub,
                  style: _small.copyWith(color: pine, fontSize: 11.5),
                ),
              ),
            ],
          ),
        ],
      ),
      color: baseColor,
      radius: 15,
      padding: 12,
    );
    Widget leaderboard(bool courses) {
      final fg = courses ? panel : ink;
      final count = courses ? widget.subjects.length : math.min(3, rank.length);
      return box(
        Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      courses
                          ? context.tr(
                              'Вопросы по предметам',
                              'Пәндер бойынша сұрақтар',
                            )
                          : context.tr(
                              'Лидеры по урокам',
                              'Сабақ бойынша үздіктер',
                            ),
                      style: bold.copyWith(color: fg),
                    ),
                  ),
                ),
                arrow(courses ? widget.analytics : widget.people),
              ],
            ),
            const SizedBox(height: 7),
            if (count == 0)
              Padding(
                padding: EdgeInsets.only(top: 16),
                child: Text(
                  context.tr('Пока нет профилей', 'Профильдер әзірге жоқ'),
                  style: _small,
                ),
              ),
            for (int i = 0; i < count; i++)
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: courses
                      ? () => widget.open(widget.subjects[i].id)
                      : widget.people,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        Text(
                          '0${i + 1}',
                          style: bold.copyWith(
                            color: fg.withValues(alpha: .75),
                            fontSize: 11,
                          ),
                        ),
                        const SizedBox(width: 9),
                        if (courses) ...[
                          Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(7),
                              color: panel,
                            ),
                            child: Icon(
                              [
                                Icons.account_balance_outlined,
                                Icons.functions,
                                Icons.menu_book_outlined,
                              ][i],
                              size: 15,
                              color: pine,
                            ),
                          ),
                          const SizedBox(width: 8),
                        ],
                        Expanded(
                          child: Text(
                            courses
                                ? widget.subjects[i].short
                                : (rank[i]['name'] as String? ??
                                      context.tr('Пользователь', 'Қолданушы')),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: bold.copyWith(
                              fontSize: 12,
                              color: fg,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Container(
                          decoration: BoxDecoration(
                            color: courses ? Colors.white24 : baseColor,
                            borderRadius: BorderRadius.circular(7),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          child: Text(
                            courses
                                ? number(widget.subjects[i].count)
                                : '${rank[i]['completed'] ?? 0}',
                            style: bold.copyWith(color: fg, fontSize: 11),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
        color: courses ? pine : panel,
        radius: 16,
        padding: 13,
        border: !courses,
      );
    }

    final overview = box(
      LayoutBuilder(
        builder: (ctx, b) {
          final tiny = b.maxWidth < 480;
          final stats = [
            stat(
              context.tr('Профили', 'Профильдер'),
              number(widget.users),
              Icons.person_outline_rounded,
              rows.isEmpty
                  ? context.tr('Всего', 'Барлығы')
                  : context.tr(
                      '+${sum(2)} за $days дн.',
                      '$days күнде +${sum(2)}',
                    ),
            ),
            stat(
              context.tr('Уроки', 'Сабақтар'),
              number(widget.lessons),
              Icons.view_in_ar_outlined,
              context.tr('3 предмета', '3 пән'),
            ),
            stat(
              context.tr('Вопросы', 'Сұрақтар'),
              number(total),
              Icons.quiz_outlined,
              context.tr('В каталоге', 'Каталогта'),
            ),
          ];

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  label(context.tr('ОБЗОР КУРСА', 'КУРСҚА ШОЛУ')),
                  FittedBox(
                    child: switcher(
                      [
                        context.tr('7 дней', '7 күн'),
                        context.tr('14 дней', '14 күн'),
                        context.tr('30 дней', '30 күн'),
                      ],
                      [7, 14, 30].indexOf(days),
                      (i) => days = [7, 14, 30][i],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 94,
                child: Row(
                  children: [
                    for (final (i, stat) in stats.indexed) ...[
                      if (i > 0) const SizedBox(width: 9),
                      Expanded(child: stat),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 13),
              if (tiny) ...[
                leaderboard(true),
                const SizedBox(height: 10),
                leaderboard(false),
              ] else
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: leaderboard(true)),
                      const SizedBox(width: 12),
                      Expanded(child: leaderboard(false)),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
    final recent = box(
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: label(context.tr('АКТИВНОСТЬ', 'БЕЛСЕНДІЛІК'))),
              TextButton(
                onPressed: widget.analytics,
                child: Text(context.tr('Подробнее', 'Толығырақ')),
              ),
              arrow(widget.analytics, dark: true),
            ],
          ),
          const SizedBox(height: 7),
          Row(
            children: [
              for (int i = 0; i < 3; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: Material(
                    color: metric == i
                        ? pine
                        : i == 0
                        ? ink
                        : baseColor,
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      onTap: () => setState(() {
                        metric = i;
                        cursor = null;
                      }),
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                metricNames[i],
                                style: bold.copyWith(
                                  color: metric == i || i == 0 ? panel : ink,
                                  fontSize: 11.5,
                                ),
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              rows.isEmpty
                                  ? '—'
                                  : number(
                                      i == 1
                                          ? series(1).reduce(math.max)
                                          : sum(i),
                                    ),
                              style: bold.copyWith(
                                color: metric == i || i == 0 ? panel : ink,
                                fontSize: 19,
                              ),
                            ),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                i == 1
                                    ? context.tr(
                                        'Пик за день',
                                        'Күндік максимум',
                                      )
                                    : i == 2
                                    ? context.tr(
                                        'Новые профили',
                                        'Жаңа профильдер',
                                      )
                                    : context.tr('За $days дн.', '$days күнде'),
                                style: _small.copyWith(
                                  fontSize: 10,
                                  color: metric == i || i == 0
                                      ? Colors.white70
                                      : muted,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 9),
          if (rows.isEmpty)
            Text(
              context.tr('Нет данных за период', 'Бұл кезеңде дерек жоқ'),
              style: _small,
            ),
          for (int i = rows.length - 1; i >= math.max(0, rows.length - 4); i--)
            Padding(
              padding: const EdgeInsets.only(top: 7),
              child: Material(
                color: baseColor,
                borderRadius: BorderRadius.circular(11),
                child: InkWell(
                  onTap: () => setState(() => cursor = i),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 13,
                          backgroundColor: cursor == i ? ink : pine,
                          child: Icon(
                            [
                              Icons.checklist_rounded,
                              Icons.people_outline,
                              Icons.person_add_alt,
                            ][metric],
                            size: 15,
                            color: panel,
                          ),
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Text(
                            '${metricNames[metric]} · ${number(values[i])}',
                            style: bold.copyWith(fontSize: 12),
                          ),
                        ),
                        Text(date(i), style: _small),
                        const SizedBox(width: 10),
                        const Icon(Icons.north_east, size: 14, color: ink),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
    final chart = SizedBox(
      height: 357,
      child: Surface(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: double.infinity,
              child: Wrap(
                spacing: 14,
                runSpacing: 10,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      label(
                        context.tr('ДИНАМИКА ПО ДНЯМ', 'КҮНДЕЛІКТІ ӨЗГЕРІС'),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        cursor == null || cursor! >= rows.length
                            ? (Publications.local
                                  ? context.tr(
                                      'Демо · последние $days дн.',
                                      'Демо · соңғы $days күн',
                                    )
                                  : context.tr(
                                      'Последние $days дн.',
                                      'Соңғы $days күн',
                                    ))
                            : '${date(cursor!)}  ·  ${metricNames[metric]}  ${number(values[cursor!])}',
                        style: _small.copyWith(
                          color: cursor == null ? muted : pine,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    rows.isEmpty
                        ? '—'
                        : '${metricNames[metric]} · ${number(metric == 1 ? values.reduce(math.max) : sum(metric))}',
                    style: bold,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            Expanded(
              child: rows.isEmpty
                  ? Center(
                      child: Text(
                        context.tr(
                          'Статистика пока недоступна',
                          'Статистика әзірге қолжетімсіз',
                        ),
                        style: _small,
                      ),
                    )
                  : LayoutBuilder(
                      builder: (ctx, b) {
                        final skip =
                            (rows.length /
                                    math.max(2, (b.maxWidth / 65).floor()))
                                .ceil();
                        final left = step > 249 ? 70.0 : 48.0;
                        final span = b.maxWidth - left - 20;
                        void pick(Offset p) => setState(
                          () => cursor =
                              ((p.dx - left) / span * (rows.length - 1))
                                  .round()
                                  .clamp(0, rows.length - 1),
                        );
                        return MouseRegion(
                          onHover: (e) => pick(e.localPosition),
                          onExit: (_) => setState(() => cursor = null),
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTapDown: (e) => pick(e.localPosition),
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Positioned(
                                  top: 24,
                                  bottom: 26,
                                  left: left,
                                  right: 20,
                                  child: CustomPaint(
                                    painter: _Curve(
                                      values,
                                      4 * step,
                                      pine,
                                      cursor,
                                    ),
                                  ),
                                ),
                                for (int i = 0; i < 5; i++)
                                  Positioned(
                                    top: 16 + (b.maxHeight - 50) * i / 4,
                                    left: 0,
                                    child: Text(
                                      number(step * (4 - i)),
                                      style: _small.copyWith(fontSize: 11),
                                    ),
                                  ),
                                for (int i = 0; i < rows.length; i++)
                                  if (i == rows.length - 1 ||
                                      i % skip == 0 &&
                                          rows.length - 1 - i >= skip)
                                    Positioned(
                                      bottom: 0,
                                      left:
                                          left -
                                          24 +
                                          span *
                                              i /
                                              math.max(1, rows.length - 1),
                                      width: 48,
                                      child: Text(
                                        date(i),
                                        textAlign: TextAlign.center,
                                        style: _small.copyWith(fontSize: 11),
                                      ),
                                    ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );

    final progress = Column(
      children: [
        Expanded(
          child: box(
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(child: label(context.tr('ПРОГРЕСС', 'ҮЛГЕРІМ'))),
                    arrow(widget.people),
                  ],
                ),
                const Spacer(),
                ClipRRect(
                  borderRadius: BorderRadius.circular(7),
                  child: SizedBox(
                    height: 23,
                    child: LayoutBuilder(
                      builder: (ctx, b) => Stack(
                        children: [
                          const Positioned.fill(
                            child: ColoredBox(color: baseColor),
                          ),
                          Container(
                            height: 23,
                            width: widget.users > 0
                                ? b.maxWidth * started / widget.users
                                : 0,
                            color: pine,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    for (final p in [
                      (context.tr('Начали', 'Бастағандар'), started),
                      (
                        context.tr('Не начали', 'Бастамағандар'),
                        widget.users - started,
                      ),
                    ])
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(p.$1, style: _small),
                            Text(
                              number(p.$2),
                              style: bold.copyWith(fontSize: 19),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 15),
        Expanded(
          child: box(
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                label(context.tr('РАБОЧАЯ ОБЛАСТЬ', 'ЖҰМЫС АЙМАҒЫ')),
                const Spacer(),
                for (final p in [
                  (
                    context.tr('Черновики', 'Жобалар'),
                    widget.drafts,
                    widget.onDrafts,
                  ),
                  (
                    context.tr('Пройдено уроков', 'Аяқталған сабақтар'),
                    completed,
                    widget.people,
                  ),
                ])
                  Padding(
                    padding: const EdgeInsets.only(top: 7),
                    child: Material(
                      color: baseColor,
                      borderRadius: BorderRadius.circular(10),
                      child: InkWell(
                        onTap: p.$3,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: 11,
                            horizontal: 10,
                          ),
                          child: Row(
                            children: [
                              Text(
                                number(p.$2),
                                style: bold.copyWith(color: pine),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  p.$1,
                                  style: _small,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const Icon(
                                Icons.north_east,
                                size: 15,
                                color: ink,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
    final featured = DecoratedBox(
      decoration: BoxDecoration(
        color: pine,
        borderRadius: BorderRadius.circular(22),
      ),
      child: CustomPaint(
        painter: _Ornament(),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text('КАТАЛОГ', style: bold.copyWith(color: panel)),
                  ),
                  arrow(() => widget.open('history')),
                ],
              ),
              const SizedBox(height: 22),
              Text(
                number(total),
                style: bold.copyWith(
                  color: panel,
                  fontSize: 37,
                  letterSpacing: -1.4,
                ),
              ),
              Text(
                context.tr('вопросов', 'сұрақ'),
                style: TextStyle(color: Colors.white),
              ),
              const Spacer(),
              box(
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final item in widget.subjects)
                      InkWell(
                        onTap: () => widget.open(item.id),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 7),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  item.short,
                                  style: bold.copyWith(
                                    color: panel,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              Text(
                                number(item.lessons),
                                style: bold.copyWith(
                                  color: panel,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    const Divider(color: Colors.white38),
                    Text(
                      context.tr(
                        'Уроки по предметам',
                        'Пәндер бойынша сабақтар',
                      ),
                      style: TextStyle(color: Colors.white, fontSize: 11),
                    ),
                  ],
                ),
                padding: 12,
                color: Colors.white12,
                radius: 14,
              ),
            ],
          ),
        ),
      ),
    );
    return LayoutBuilder(
      builder: (ctx, b) {
        final wide = b.maxWidth >= 950;
        final count = b.maxWidth >= 750
            ? 6
            : b.maxWidth >= 460
            ? 3
            : 2;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.tr('С возвращением!', 'Қош келдіңіз!'),
                        style: bold.copyWith(
                          fontSize: b.maxWidth < 600 ? 22 : 28,
                          letterSpacing: -.9,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        Publications.local
                            ? context.tr(
                                'Обзор Qadam Studio · Демо-данные',
                                'Qadam Studio · Демо деректер',
                              )
                            : context.tr(
                                'Обзор учебной платформы Qadam',
                                'Qadam оқу платформасына шолу',
                              ),
                        style: _small,
                      ),
                    ],
                  ),
                ),
                if (b.maxWidth >= 540)
                  FilledButton.icon(
                    onPressed: widget.refresh,
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white60,
                      foregroundColor: ink,
                    ),
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    label: Text(
                      context.tr('Обновить данные', 'Деректерді жаңарту'),
                    ),
                  )
                else
                  IconButton(
                    onPressed: widget.refresh,
                    icon: const Icon(Icons.refresh),
                  ),
              ],
            ),
            const SizedBox(height: 17),
            Wrap(
              spacing: 14,
              runSpacing: 12,
              children: [
                for (final a in actions)
                  SizedBox(
                    width: (b.maxWidth - 14 * (count - 1)) / count,
                    height: 82,
                    child: a,
                  ),
              ],
            ),
            const SizedBox(height: 18),
            if (wide)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 60, child: overview),
                  const SizedBox(width: 16),
                  Expanded(flex: 40, child: recent),
                ],
              )
            else ...[
              overview,
              const SizedBox(height: 15),
              recent,
            ],
            const SizedBox(height: 16),
            if (wide)
              SizedBox(
                height: 357,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(flex: 48, child: chart),
                    const SizedBox(width: 16),
                    Expanded(flex: 27, child: progress),
                    const SizedBox(width: 16),
                    Expanded(flex: 25, child: featured),
                  ],
                ),
              )
            else ...[
              chart,
              const SizedBox(height: 15),
              if (b.maxWidth >= 510)
                SizedBox(
                  height: 357,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: progress),
                      const SizedBox(width: 14),
                      Expanded(child: featured),
                    ],
                  ),
                )
              else ...[
                SizedBox(height: 357, child: progress),
                const SizedBox(height: 15),
                SizedBox(height: 330, child: featured),
              ],
            ],
          ],
        );
      },
    );
  }
}

class _Curve extends CustomPainter {
  _Curve(this.values, this.peak, this.color, this.cursor);
  final List<int> values;
  final int peak;
  final Color color;
  final int? cursor;
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final grid = Paint()..color = line;
    for (int i = 0; i <= 4; i++) {
      for (double x = 0; x < w; x += 7) {
        canvas.drawLine(Offset(x, h * i / 4), Offset(x + 4, h * i / 4), grid);
      }
    }
    final path = Path();
    for (final (i, n) in values.indexed) {
      final x = w * i / math.max(1, values.length - 1), y = h - h * n / peak;
      final width = math.min(36.0, w / values.length * .56);
      final rect = Rect.fromLTRB(x - width / 2, y, x + width / 2, h);
      final bar = RRect.fromRectAndCorners(
        rect,
        topLeft: const Radius.circular(5),
        topRight: const Radius.circular(5),
      );
      canvas.drawRRect(bar, Paint()..color = cursor == i ? ink : color);
      canvas.save();
      canvas.clipRRect(bar);
      for (double z = -width; z < rect.height + width; z += 5) {
        canvas.drawLine(
          Offset(rect.left, rect.top + z),
          Offset(rect.right, rect.top + z - width),
          Paint()..color = Colors.white24,
        );
      }
      canvas.restore();
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = ink,
    );
    for (final (i, n) in values.indexed) {
      final p = Offset(
        w * i / math.max(1, values.length - 1),
        h - h * n / peak,
      );
      canvas.drawCircle(p, 3.6, Paint()..color = ink);
      canvas.drawCircle(p, 2.2, Paint()..color = panel);
      if (cursor == i || values.length <= 7) {
        final t = TextPainter(
          text: TextSpan(
            text: number(n),
            style: _small.copyWith(
              color: ink,
              fontWeight: FontWeight.bold,
              fontSize: 10,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        final rect = Rect.fromCenter(
          center: p.translate(0, -15),
          width: t.width + 11,
          height: 16,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(6)),
          Paint()..color = baseColor,
        );
        t.paint(canvas, rect.center - Offset(t.width / 2, t.height / 2));
      }
    }
  }

  @override
  bool shouldRepaint(_Curve old) => true;
}

class _Ornament extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.translate(size.width - 27, 102);
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..color = const Color(0x24ffffff)
      ..strokeWidth = 1.5;
    for (final r in [48.0, 58.0, 64.0, 106.0, 112.0, 129.0]) {
      canvas.drawCircle(Offset.zero, r, pen);
    }
    for (int i = 0; i < 32; i++) {
      canvas.rotate(math.pi / 16);
      canvas.drawPath(
        Path()
          ..moveTo(0, 48)
          ..lineTo(8, 90)
          ..lineTo(0, 140)
          ..lineTo(-8, 90)
          ..close(),
        pen..strokeWidth = .7,
      );
    }
    for (int i = 0; i < 2; i++) {
      canvas.rotate(math.pi / 2);
      for (double y = -15; y <= 15; y += 10) {
        canvas.drawLine(Offset(-45, y), Offset(45, y), pen..strokeWidth = 2.2);
      }
    }
  }

  @override
  bool shouldRepaint(_Ornament old) => false;
}
