import 'studio_language.dart';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../data/repository.dart';
import 'landscape.dart';
import 'studio_shell.dart';

typedef SubjectStats = ({
  String id,
  String title,
  String short,
  int count,
  int lessons,
  Color color,
  IconData icon,
});
List<SubjectStats> subjectStats(ContentBundle data, {String lang = 'ru'}) => [
  for (final s in data.subjects)
    (
      id: s.id,
      title: s.title.of(lang),
      short: s.shortTitle.of(lang),
      count:
          data.subjectIds(s.id).length +
          (s.id == 'history'
              ? data.historyCases.fold<int>(0, (sum, l) => sum + l.ids.length)
              : 0),
      lessons: data.lessons.where((l) => l.subject == s.id).length,
      color: switch (s.id) {
        'history' => const Color(0xff414bff),
        'math' => const Color(0xff8790ff),
        _ => const Color(0xffffa578),
      },
      icon: switch (s.id) {
        'history' => Icons.account_balance_rounded,
        'math' => Icons.calculate_rounded,
        _ => Icons.auto_stories_rounded,
      },
    ),
];

const chartTitle = TextStyle(
  fontSize: 17,
  fontWeight: FontWeight.w600,
  letterSpacing: -.35,
  color: ink,
);

class Surface extends StatelessWidget {
  const Surface({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: line),
      color: panel,
      boxShadow: const [
        BoxShadow(
          blurRadius: 8,
          offset: Offset(0, 2),
          color: Color(0x04172e22),
        ),
      ],
    ),
    child: Material(
      color: Colors.transparent,
      child: Padding(
        padding: EdgeInsets.all(
          MediaQuery.sizeOf(context).width < 540 ? 16 : 20,
        ),
        child: child,
      ),
    ),
  );
}

class SectionsChart extends StatefulWidget {
  const SectionsChart({
    super.key,
    required this.catalog,
    required this.subjects,
  });
  final ContentBundle catalog;
  final List<SubjectStats> subjects;
  @override
  State<SectionsChart> createState() => _SectionsChartState();
}

class _SectionsChartState extends State<SectionsChart> {
  String subject = 'history';
  int? active;
  @override
  Widget build(BuildContext context) {
    final sections = widget.catalog.forSubject(subject);
    final counts = sections.map((s) => s.ids.length).toList();
    if (counts.isEmpty) {
      return Surface(child: Text(context.tr('Нет уроков', 'Сабақ жоқ')));
    }
    final peak = counts.reduce(math.max);
    final step = math.max(1, (peak / 4).ceil());
    final i = active != null && active! < counts.length
        ? active!
        : counts.indexOf(peak);
    final current = widget.subjects.firstWhere((s) => s.id == subject);
    final color = current.color;
    return Surface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  context.tr(
                    'Вопросы по разделам',
                    'Бөлімдер бойынша сұрақтар',
                  ),
                  style: chartTitle,
                ),
              ),
              const SizedBox(width: 6),
              PopupMenuButton<String>(
                tooltip: context.tr('Выбрать предмет', 'Пән таңдау'),
                initialValue: subject,
                onSelected: (s) => setState(() {
                  subject = s;
                  active = null;
                }),
                itemBuilder: (_) => [
                  for (final s in widget.subjects)
                    PopupMenuItem(value: s.id, child: Text(s.title)),
                ],
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: line),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        current.short,
                        style: const TextStyle(
                          fontSize: 13,
                          color: ink,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(Icons.expand_more, size: 16, color: muted),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            context.tr(
              'В уроках · ${number(counts.reduce((a, b) => a + b))}',
              'Сабақтарда · ${number(counts.reduce((a, b) => a + b))}',
            ),
            style: const TextStyle(fontSize: 13, color: muted),
          ),
          const SizedBox(height: 17),
          SizedBox(
            height: 167,
            child: LayoutBuilder(
              builder: (context, box) {
                final h = box.maxHeight - 34;
                return Stack(
                  children: [
                    for (int tick = 0; tick <= 4; tick++)
                      Positioned(
                        top: h * tick / 4,
                        left: 0,
                        right: 0,
                        height: 16,
                        child: Row(
                          children: [
                            SizedBox(
                              width: 32,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  '${step * (4 - tick)}',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: muted,
                                  ),
                                ),
                              ),
                            ),
                            const Expanded(
                              child: Divider(
                                height: 1,
                                thickness: 1,
                                color: Color(0xffe4e7ef),
                              ),
                            ),
                          ],
                        ),
                      ),
                    Positioned.fill(
                      left: 32,
                      top: 8,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          for (final (j, n) in counts.indexed)
                            Expanded(
                              child: Semantics(
                                label: context.tr(
                                  '${sections[j].title.ru}, вопросов $n',
                                  '${sections[j].title.kk}, $n сұрақ',
                                ),
                                selected: i == j,
                                button: true,
                                child: MouseRegion(
                                  onEnter: (_) => setState(() => active = j),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(6),
                                    onTap: () => setState(() => active = j),
                                    onFocusChange: (focus) {
                                      if (focus) setState(() => active = j);
                                    },
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        FractionallySizedBox(
                                          widthFactor: .68,
                                          child: AnimatedContainer(
                                            duration: const Duration(
                                              milliseconds: 220,
                                            ),
                                            curve: Curves.easeOut,
                                            height: h * n / (4 * step),
                                            constraints: const BoxConstraints(
                                              maxWidth: 34,
                                            ),
                                            decoration: BoxDecoration(
                                              color: j == i
                                                  ? color
                                                  : Color.lerp(
                                                      color,
                                                      panel,
                                                      .55,
                                                    ),
                                              borderRadius:
                                                  const BorderRadius.vertical(
                                                    top: Radius.circular(5),
                                                  ),
                                            ),
                                          ),
                                        ),
                                        SizedBox(
                                          height: 26,
                                          child: Center(
                                            child: FittedBox(
                                              fit: BoxFit.scaleDown,
                                              child: Text(
                                                '${j + 1}',
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: i == j
                                                      ? FontWeight.bold
                                                      : FontWeight.w400,
                                                  color: i == j ? ink : muted,
                                                ),
                                              ),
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
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(Icons.circle, size: 9, color: color),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${i + 1}. ${sections[i].title.of(context.studioLang)}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    color: ink,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                number(counts[i]),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: ink,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class Distribution extends StatefulWidget {
  const Distribution({super.key, required this.subjects, required this.open});
  final List<SubjectStats> subjects;
  final ValueChanged<String> open;
  @override
  State<Distribution> createState() => _DistributionState();
}

class _DistributionState extends State<Distribution> {
  bool lessons = false;
  @override
  Widget build(BuildContext context) {
    final subjects = widget.subjects;
    final values = [for (final s in subjects) lessons ? s.lessons : s.count];
    final total = values.fold<int>(0, (a, b) => a + b);
    return Surface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            runSpacing: 6,
            spacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                context.tr('По предметам', 'Пәндер бойынша'),
                style: chartTitle,
              ),
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: baseColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final option in [false, true])
                      Semantics(
                        selected: option == lessons,
                        child: Material(
                          color: option == lessons
                              ? selectedTone
                              : Colors.transparent,
                          elevation: option == lessons ? 1 : 0,
                          shadowColor: Colors.black26,
                          borderRadius: BorderRadius.circular(8),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(8),
                            onTap: () => setState(() => lessons = option),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 6,
                                horizontal: 9,
                              ),
                              child: Text(
                                option
                                    ? context.tr('Уроки', 'Сабақтар')
                                    : context.tr('Вопросы', 'Сұрақтар'),
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: option == lessons ? ink : muted,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Center(
            child: CustomPaint(
              painter: _Donut(values, subjects),
              child: SizedBox.square(
                dimension: 141,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        number(total),
                        style: const TextStyle(
                          color: ink,
                          fontSize: 25,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -.8,
                        ),
                      ),
                      Text(
                        lessons
                            ? context.tr('уроков', 'сабақ')
                            : context.tr('вопросов', 'сұрақ'),
                        style: const TextStyle(fontSize: 12, color: muted),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          for (final (i, s) in subjects.indexed)
            InkWell(
              onTap: () => widget.open(s.id),
              borderRadius: BorderRadius.circular(6),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Icon(Icons.circle, color: s.color, size: 10),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        s.short,
                        style: const TextStyle(color: ink, fontSize: 13),
                      ),
                    ),
                    Text(
                      number(values[i]),
                      style: const TextStyle(
                        color: ink,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(
                      width: 62,
                      child: Text(
                        '${(100 * values[i] / math.max(total, 1)).toStringAsFixed(1).replaceAll('.', ',')}%',
                        textAlign: TextAlign.right,
                        style: const TextStyle(color: muted, fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Donut extends CustomPainter {
  const _Donut(this.values, this.subjects);
  final List<int> values;
  final List<SubjectStats> subjects;
  @override
  void paint(Canvas canvas, Size size) {
    final total = values.fold<int>(0, (a, b) => a + b);
    final rect = (Offset.zero & size).deflate(10);
    final brush = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 19;
    double from = -math.pi / 2;
    for (final (i, count) in values.indexed) {
      final angle = 2 * math.pi * count / math.max(1, total);
      final gap = math.min(.055, angle * .15);
      canvas.drawArc(
        rect,
        from + gap / 2,
        angle - gap,
        false,
        brush..color = subjects[i].color,
      );
      from += angle;
    }
  }

  @override
  bool shouldRepaint(_Donut old) => true;
}
