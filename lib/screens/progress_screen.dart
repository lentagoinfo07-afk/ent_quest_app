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
    const heading = TextStyle(fontSize: 18, fontWeight: FontWeight.w600);
    final activeDays = dates.where((d) => active.contains(date(d))).length;
    return Material(
      color: qc.canvas,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  tr('Прогресс', 'Прогресс', 'Progress'),
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -.5,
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
          const SizedBox(height: 24),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              Text(
                tr('Оқу белсенділігі', 'Активность', 'Study activity'),
                style: heading,
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.local_fire_department_rounded,
                    color: qc.accentInk,
                    size: 18,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    tr(
                      '${c.streak} күн қатарынан',
                      'Дней подряд: ${c.streak}',
                      '${c.streak} day streak',
                    ),
                    style: TextStyle(
                      color: qc.accentInk,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${short(dates.first)} – ${short(dates.last)}   ·   ${tr("Белсенді күндер", "Активных дней", "Active days")} $activeDays/$days',
            style: TextStyle(color: qc.inkMuted, fontSize: 14),
          ),
          const SizedBox(height: 24),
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
                style: monoStyle(size: 15, color: qc.accentInk),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 152,
            child: Stack(
              children: [
                for (final y in [0.0, 40.0, 80.0, 120.0])
                  Positioned(
                    top: y,
                    left: 0,
                    right: 0,
                    child: Divider(height: 1, color: qc.border),
                  ),
                Row(
                  children: [
                    for (int i = 0; i < days; i++)
                      Expanded(
                        child: Semantics(
                          label: '${short(dates[i])}: ${counts[i] ?? "—"}',
                          selected: i == index,
                          button: true,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(8),
                            onTap: () => setState(() => selected = i),
                            child: Column(
                              children: [
                                SizedBox(
                                  height: 120,
                                  child: Align(
                                    alignment: Alignment.bottomCenter,
                                    child: counts[i] == null
                                        ? Text(
                                            '—',
                                            style: TextStyle(
                                              color: qc.inkMuted,
                                            ),
                                          )
                                        : Padding(
                                            padding: EdgeInsets.symmetric(
                                              horizontal: days > 10 ? 3 : 6,
                                            ),
                                            child: TweenAnimationBuilder<double>(
                                              key: ValueKey((
                                                date(dates[i]),
                                                c.tabIndex == 3,
                                              )),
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
                                                  3.0,
                                                  counts[i]! * 120 / peak,
                                                ),
                                              ),
                                              builder: (_, h, child) => Container(
                                                width: 32,
                                                height: h,
                                                decoration: BoxDecoration(
                                                  color: i == index
                                                      ? qc.accent
                                                      : qc.accent.withValues(
                                                          alpha: .30,
                                                        ),
                                                  borderRadius:
                                                      const BorderRadius.vertical(
                                                        top: Radius.circular(6),
                                                      ),
                                                ),
                                              ),
                                            ),
                                          ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Expanded(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      days == 7
                                          ? labels[dates[i].weekday - 1]
                                          : '${dates[i].day}',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: i == index
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                        color: i == index
                                            ? qc.accentInk
                                            : qc.inkMuted,
                                      ),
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
          if (counts.contains(null))
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                tr(
                  '— жауап саны сақталмаған',
                  '— число ответов не сохранено',
                  '— count unavailable',
                ),
                style: TextStyle(color: qc.inkMuted, fontSize: 12),
              ),
            ),
          Divider(height: 48, color: qc.border),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            children: [
              Text(
                tr('Болжамды ұпай', 'Прогноз балла', 'Estimated score'),
                style: heading,
              ),
              _Menu<String>(
                value: subject,
                options: filters,
                onSelect: (v) => setState(() => subject = v),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '$score',
                  style: monoStyle(size: 36, color: qc.ink),
                ),
                TextSpan(
                  text: ' / $maxScore',
                  style: monoStyle(color: qc.inkMuted, size: 20),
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
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                Text(
                  '${c.points(s)} / ${s.entPoints}',
                  style: monoStyle(size: 14, color: qc.inkMuted),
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
                color: qc.accent,
                backgroundColor: qc.border,
                minHeight: 8,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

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
      elevation: 0,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: qc.border),
        borderRadius: BorderRadius.circular(16),
      ),
      position: PopupMenuPosition.under,
      offset: const Offset(0, 8),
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
                  Icon(Icons.check_rounded, color: qc.accentInk, size: 20),
              ],
            ),
          ),
      ],
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              options[value]!,
              style: TextStyle(
                color: qc.accentInk,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 4),
            Icon(Icons.expand_more_rounded, color: qc.accentInk, size: 20),
          ],
        ),
      ),
    );
  }
}
