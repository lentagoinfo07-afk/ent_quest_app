import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../data/i18n.dart';
import '../state/qadam_controller.dart';

import '../theme/qadam_theme.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key, required this.controller});
  final QadamController controller;
  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  int days = 7;
  int? selected;
  String subject = 'all';
  String tr(String kk, String ru, String en) =>
      AppCopy.tr(widget.controller.lang, kk: kk, ru: ru, en: en);
  String date(DateTime d) => d.toIso8601String().substring(0, 10);
  String short(DateTime d) =>
      '${d.day.toString().padLeft(2, "0")}.${d.month.toString().padLeft(2, "0")}';

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final now = DateTime.now();
    final dates = List.generate(
      days,
      (i) => DateTime(now.year, now.month, now.day - days + i + 1),
    );
    final labels = AppCopy.weekLabels(c.lang);
    final active = c.activeDates.toSet();
    int? count(DateTime d) {
      final key = date(d);
      if (key == c.lastActiveDate) return c.answeredToday;
      return c.dailyAnswers[key] ?? (active.contains(key) ? null : 0);
    }

    final counts = dates.map(count).toList();
    final peak = counts.whereType<int>().fold<int>(
      math.max(1, c.dailyGoal),
      math.max,
    );
    final index = selected ?? days - 1;
    final subjects = c.content!.subjects;
    final filters = {
      'all': tr('Барлық пән', 'Все предметы', 'All subjects'),
      for (final s in subjects) s.id: AppCopy.subjectShort(c.lang, s.id),
    };
    final visible = subjects.where((s) => subject == 'all' || s.id == subject);
    final score = visible.fold<int>(0, (sum, s) => sum + c.points(s));
    final maxScore = visible.fold<int>(0, (sum, s) => sum + s.entPoints);
    final qc = context.qc;
    return Material(
      color: qc.canvas,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 19, 16, 28),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  tr('Прогресс', 'Прогресс', 'Progress'),
                  style: const TextStyle(
                    fontSize: 27,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -.8,
                  ),
                ),
              ),
              _Menu<int>(
                value: days,
                options: {
                  for (final n in [7, 10, 14])
                    n: tr('$n күн', '$n дней', '$n days'),
                },
                onSelect: (v) => setState(() {
                  days = v;
                  selected = null;
                }),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(17),
            decoration: _surface(qc),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tr('Әдет трекері', 'Трекер привычки', 'Habit tracker'),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  tr(
                    'Күніне ${c.dailyGoal} сұрақ',
                    'По ${c.dailyGoal} вопросов в день',
                    '${c.dailyGoal} questions a day',
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    for (final d in dates.skip(dates.length - 7))
                      Expanded(
                        child: Builder(
                          builder: (context) {
                            final n = count(d) ?? 0;
                            final done = n >= c.dailyGoal;
                            return Tooltip(
                              message: '${short(d)} · $n / ${c.dailyGoal}',
                              child: Column(
                                children: [
                                  SizedBox.square(
                                    dimension: 30,
                                    child: Stack(
                                      alignment: Alignment.center,
                                      children: [
                                        CircularProgressIndicator(
                                          value: (n / math.max(1, c.dailyGoal))
                                              .clamp(0, 1),
                                          color: qc.accent,
                                          backgroundColor: qc.border,
                                          strokeWidth: 3,
                                        ),
                                        if (done)
                                          Icon(
                                            Icons.check_rounded,
                                            color: qc.accent,
                                            size: 18,
                                          )
                                        else
                                          Text(
                                            '$n',
                                            style: const TextStyle(
                                              fontSize: 11,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 7),
                                  Text(
                                    '${d.day}',
                                    style: TextStyle(
                                      color: qc.inkMuted,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  '${tr('Мақсат орындалған күндер', 'Дней с выполненной целью', 'Days on target')}  ·  ${dates.skip(dates.length - 7).where((d) => (count(d) ?? 0) >= c.dailyGoal).length}/7',
                  style: TextStyle(
                    color: qc.accentInk,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.fromLTRB(10, 19, 10, 10),
            decoration: _surface(qc),
            child: Column(
              children: [
                Text(
                  tr('Оқу белсенділігі', 'Активность', 'Study activity'),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${short(dates.first)}  –  ${short(dates.last)}   ·   ${tr("Белсенді күндер", "Активных дней", "Active days")} ${dates.where((d) => active.contains(date(d))).length}/$days',
                  style: TextStyle(color: qc.inkMuted, fontSize: 13),
                ),
                const SizedBox(height: 20),
                Stack(
                  children: [
                    for (final (inset, top) in [(24.0, 0.0), (12.0, 8.0)])
                      Positioned(
                        top: top,
                        left: inset,
                        right: inset,
                        child: Container(
                          height: 65,
                          decoration: _surface(
                            qc,
                            color: top == 0 ? qc.border : qc.surfaceSoft,
                          ),
                        ),
                      ),
                    Container(
                      margin: const EdgeInsets.only(top: 17),
                      padding: const EdgeInsets.fromLTRB(12, 20, 12, 12),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [qc.surface, qc.canvas],
                        ),
                        border: Border.all(color: qc.border),
                        borderRadius: BorderRadius.circular(17),
                        boxShadow: const [
                          BoxShadow(color: Colors.black12, blurRadius: 18),
                        ],
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  tr('Жауаптар', 'Ответы', 'Answers'),
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              Text(
                                '${short(dates[index])}  ·  ${counts[index] ?? "—"}',
                                style: TextStyle(
                                  color: qc.inkMuted,
                                  fontSize: 13,
                                  fontFeatures: [FontFeature.tabularFigures()],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 15),
                          SizedBox(
                            height: 128,
                            child: Stack(
                              children: [
                                for (final y in [0.0, 42.0, 84.0])
                                  Positioned(
                                    top: y,
                                    left: 0,
                                    right: 0,
                                    child: Divider(height: 1, color: qc.border),
                                  ),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    for (int i = 0; i < days; i++)
                                      Expanded(
                                        child: InkWell(
                                          onTap: () =>
                                              setState(() => selected = i),
                                          child: Semantics(
                                            label:
                                                '${short(dates[i])}: ${counts[i] ?? "—"}',
                                            selected: i == index,
                                            child: Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.end,
                                              children: [
                                                if (counts[i] == null)
                                                  Text(
                                                    '—',
                                                    style: TextStyle(
                                                      color: qc.inkMuted,
                                                    ),
                                                  ),
                                                Padding(
                                                  padding: EdgeInsets.symmetric(
                                                    horizontal: days > 10
                                                        ? 2
                                                        : 4,
                                                  ),
                                                  child: TweenAnimationBuilder<double>(
                                                    key: ValueKey(
                                                      c.tabIndex == 3,
                                                    ),
                                                    duration:
                                                        MediaQuery.disableAnimationsOf(
                                                          context,
                                                        )
                                                        ? Duration.zero
                                                        : Duration(
                                                            milliseconds:
                                                                650 + i * 45,
                                                          ),
                                                    curve: Curves.easeOutCubic,
                                                    tween: Tween(
                                                      begin: 0,
                                                      end: math.max(
                                                        4.0,
                                                        (counts[i] ?? 0) *
                                                            98 /
                                                            peak,
                                                      ),
                                                    ),
                                                    builder: (_, h, child) => Container(
                                                      height: h,
                                                      decoration: BoxDecoration(
                                                        borderRadius:
                                                            const BorderRadius.vertical(
                                                              top:
                                                                  Radius.circular(
                                                                    7,
                                                                  ),
                                                            ),
                                                        gradient: LinearGradient(
                                                          begin: Alignment
                                                              .topCenter,
                                                          end: Alignment
                                                              .bottomCenter,
                                                          colors: i == index
                                                              ? [
                                                                  qc.math,
                                                                  qc.mathLip,
                                                                ]
                                                              : [
                                                                  qc.math
                                                                      .withValues(
                                                                        alpha:
                                                                            .52,
                                                                      ),
                                                                  qc.math
                                                                      .withValues(
                                                                        alpha:
                                                                            .22,
                                                                      ),
                                                                ],
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(height: 9),
                                                FittedBox(
                                                  child: Text(
                                                    days == 7
                                                        ? labels[dates[i]
                                                                  .weekday -
                                                              1]
                                                        : '${dates[i].day}',
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      color: i == index
                                                          ? qc.math
                                                          : qc.inkMuted,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      top: 4,
                      right: 14,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: qc.math,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: const [
                            BoxShadow(color: Color(0x26336cff), blurRadius: 17),
                          ],
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.local_fire_department_rounded,
                              color: Colors.white,
                              size: 15,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              tr(
                                '${c.streak} күн қатарынан',
                                'Дней подряд: ${c.streak}',
                                '${c.streak} day streak',
                              ),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                if (counts.contains(null))
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      tr(
                        '— жауап саны сақталмаған',
                        '— число ответов не сохранено',
                        '— count unavailable',
                      ),
                      style: TextStyle(color: qc.inkMuted, fontSize: 12),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            decoration: _surface(qc),
            padding: const EdgeInsets.all(17),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        tr('Болжамды ұпай', 'Прогноз балла', 'Estimated score'),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    _Menu<String>(
                      value: subject,
                      options: filters,
                      onSelect: (v) => setState(() => subject = v),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: '$score',
                        style: const TextStyle(
                          fontSize: 39,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      TextSpan(
                        text: ' / $maxScore',
                        style: TextStyle(color: qc.inkMuted, fontSize: 21),
                      ),
                    ],
                  ),
                ),
                for (final s in visible) ...[
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          AppCopy.subjectFull(c.lang, s.id),
                          style: const TextStyle(fontSize: 14),
                        ),
                      ),
                      Text(
                        '${c.points(s)} / ${s.entPoints}',
                        style: TextStyle(color: qc.inkMuted, fontSize: 13),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TweenAnimationBuilder<double>(
                    key: ValueKey((s.id, c.tabIndex == 3)),
                    duration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : const Duration(milliseconds: 680),
                    tween: Tween(begin: 0, end: c.points(s) / s.entPoints),
                    curve: Curves.easeOutCubic,
                    builder: (_, v, child) => LinearProgressIndicator(
                      value: v,
                      color: qc.math,
                      backgroundColor: qc.border,
                      minHeight: 7,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

BoxDecoration _surface(QadamColors qc, {Color? color}) => BoxDecoration(
  color: color ?? qc.surface,
  borderRadius: BorderRadius.circular(21),
  border: Border.all(color: qc.border),
);

class _Menu<T> extends StatelessWidget {
  const _Menu({
    required this.value,
    required this.options,
    required this.onSelect,
  });
  final T value;
  final Map<T, String> options;
  final ValueChanged<T> onSelect;
  @override
  Widget build(BuildContext context) {
    final qc = context.qc;
    return PopupMenuButton<T>(
      color: qc.surface,
      surfaceTintColor: Colors.transparent,
      shadowColor: Colors.black26,
      elevation: 16,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: qc.border),
        borderRadius: BorderRadius.circular(16),
      ),
      position: PopupMenuPosition.under,
      offset: const Offset(0, 6),
      onSelected: onSelect,
      itemBuilder: (_) => [
        for (final entry in options.entries)
          PopupMenuItem(
            value: entry.key,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    entry.value,
                    style: TextStyle(color: qc.ink, fontSize: 14),
                  ),
                ),
                if (entry.key == value)
                  Icon(Icons.check_rounded, color: qc.math, size: 19),
              ],
            ),
          ),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 11),
        decoration: _surface(qc, color: qc.surfaceSoft),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              options[value]!,
              style: TextStyle(color: qc.ink, fontSize: 13),
            ),
            const SizedBox(width: 6),
            Icon(Icons.expand_more_rounded, color: qc.inkMuted, size: 17),
          ],
        ),
      ),
    );
  }
}
