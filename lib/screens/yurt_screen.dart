import '../widgets/tactile_widgets.dart';
import '../widgets/yurt_interior.dart';
import 'lesson_screen.dart';
import 'package:flutter/material.dart';
import '../data/i18n.dart';
import '../state/qadam_controller.dart';
import '../theme/qadam_theme.dart';
import '../widgets/barys_mascot.dart';
import '../widgets/hearth_fire.dart';
import '../widgets/yurt_widget.dart';

class YurtScreen extends StatefulWidget {
  const YurtScreen({super.key, required this.controller});
  final QadamController controller;
  @override
  State<YurtScreen> createState() => _YurtScreenState();
}

class _YurtScreenState extends State<YurtScreen> {
  bool inside = false;
  int? preview;
  int selected = 0;
  int? target;
  bool missed = false;
  final found = <int>{};
  late final order = List.generate(8, (i) => i)..shuffle();

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.controller,
    builder: (_, child) => page(context),
  );

  Widget page(BuildContext context) {
    final c = widget.controller;
    final qc = context.qc;
    final lang = c.lang;
    final parts = c.unlockedYurtParts;
    String tr(String kk, String ru, String en) =>
        AppCopy.tr(lang, kk: kk, ru: ru, en: en);
    final objects = [
      (
        tr('Ошақ', 'Очаг', 'Hearth'),
        tr(
          'Ошақта от жағып, ас пісірген. Күн сайын оқысаң, от жанып тұрады.',
          'На огне готовили еду. Занимайся каждый день, чтобы поддерживать огонь.',
          'The hearth was used for cooking. Study daily to keep it lit.',
        ),
      ),
      (
        tr('Сандық', 'Сундук', 'Chest'),
        tr(
          'Сандықта киім-кешек пен бағалы заттарды сақтаған.',
          'В сундуке хранили одежду и ценные вещи.',
          'Clothes and valuables were stored in the chest.',
        ),
      ),
      (
        tr('Домбыра', 'Домбра', 'Dombra'),
        tr(
          'Екі ішекті аспаппен күй тартып, ән сүйемелдейді.',
          'На двухструнной домбре исполняют кюи и сопровождают пение.',
          'This two-string instrument plays kuis and accompanies songs.',
        ),
      ),
      (
        tr('Текемет', 'Текемет', 'Tekemet'),
        tr(
          'Өрнекті киізді еденге төсейді. Ол жердің суығын өткізбейді.',
          'Узорный войлок на полу защищает от холода.',
          'Patterned felt insulates the floor.',
        ),
      ),
      (
        tr('Көрпе', 'Стёганые одеяла', 'Quilts'),
        tr(
          'Көрпені қабаттап жинап, қажет кезде төсекке жаяды.',
          'Одеяла складывают стопкой и расстилают перед сном.',
          'Quilts are stacked by day and spread out at night.',
        ),
      ),
      (
        tr('Дастарқан', 'Дастархан', 'Dastarkhan'),
        tr(
          'Дастарқан басында қонақтарға шай мен дәм ұсынады.',
          'За дастарханом гостям подают чай и угощение.',
          'Guests gather here for tea and food.',
        ),
      ),
      (
        tr('Торсық', 'Торсык', 'Torsyk'),
        tr(
          'Былғары ыдысқа жолға шыққанда сусын құйған.',
          'В кожаном сосуде брали напитки в дорогу.',
          'A leather flask carried drinks on journeys.',
        ),
      ),
      (
        tr('Тұскиіз', 'Тускииз', 'Tuskiiz'),
        tr(
          'Оюлы тұскиізді қабырғаға іліп, үйдің ішін безендіреді.',
          'Узорное панно вешают на стену для украшения юрты.',
          'This patterned hanging decorates the wall.',
        ),
      ),
    ];
    final shown = preview ?? (parts == 0 ? 4 : parts);
    final mood = c.missedDay
        ? BarysMood.sleeping
        : c.answeredToday >= c.dailyGoal
        ? BarysMood.celebrating
        : BarysMood.greeting;
    final yurtStages = [
      (
        idx: 1,
        name: AppCopy.tr(lang, kk: 'Кереге', ru: 'Кереге', en: 'Kerege'),
        desc: AppCopy.tr(
          lang,
          kk: '1-сабақ · ағаш қаңқасы',
          ru: '1 урок · решётчатые стены',
          en: '1 lesson · lattice walls',
        ),
      ),
      (
        idx: 2,
        name: AppCopy.tr(lang, kk: 'Уықтар', ru: 'Уыки', en: 'Uyki'),
        desc: AppCopy.tr(
          lang,
          kk: '2-сабақ · күмбез уықтары',
          ru: '2 урока · жерди купола',
          en: '2 lessons · dome poles',
        ),
      ),
      (
        idx: 3,
        name: AppCopy.tr(lang, kk: 'Киіз', ru: 'Киіз', en: 'Kiiz'),
        desc: AppCopy.tr(
          lang,
          kk: '3-сабақ · киіз жабын мен басқұр',
          ru: '3 урока · войлочный купол',
          en: '3 lessons · felt cover',
        ),
      ),
      (
        idx: 4,
        name: AppCopy.tr(lang, kk: 'Шаңырақ', ru: 'Шаңырақ', en: 'Shanyrak'),
        desc: AppCopy.tr(
          lang,
          kk: '40 сұрақтық тест · алтын күмбез',
          ru: 'Тест на 40 вопросов · венец юрты',
          en: '40-item test · crown ring',
        ),
      ),
    ];

    void choose(int i) {
      setState(() {
        if (target == null) {
          selected = i;
          return;
        }
        missed = i != target;
        if (missed) return;
        selected = i;
        found.add(i);
        target = found.length == objects.length ? null : order[found.length];
      });
    }

    void task() async {
      if (parts >= 3) {
        c.setTab(parts == 3 ? 1 : 2);
        Navigator.pop(context);
        return;
      }
      final bundle = c.content!;
      final lesson = [
        ...c.section.lessons,
        ...bundle.lessons,
      ].firstWhere((l) => !c.completedLessons.containsKey(l.id));
      c.selectSection(
        bundle.sections.firstWhere((s) => s.lessons.contains(lesson)),
      );
      setState(() => preview = null);
      await openLesson(context, c, lesson);
    }

    final playing = target != null;
    final finished = found.length == objects.length;
    return Scaffold(
      backgroundColor: qc.canvas,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Column(
              children: [
                Row(
                  children: [
                    const BackButton(),
                    Expanded(
                      child: Text(
                        tr('Менің киіз үйім', 'Моя юрта', 'My yurt'),
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    HearthFireIcon(active: c.streak > 0, size: 24),
                    Padding(
                      padding: const EdgeInsets.only(right: 16, left: 4),
                      child: Text(
                        tr(
                          '${c.streak} күн',
                          '${c.streak} дн.',
                          '${c.streak} days',
                        ),
                        style: monoStyle(size: 13, color: qc.amber),
                      ),
                    ),
                  ],
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(14, 6, 14, 24),
                    children: [
                      Row(
                        children: [
                          for (final i in [false, true]) ...[
                            if (i) const SizedBox(width: 10),
                            Expanded(
                              child: TactileButton(
                                height: 46,
                                backgroundColor: inside == i
                                    ? qc.accentSoft
                                    : qc.surface,
                                borderColor: inside == i
                                    ? qc.accent
                                    : qc.border,
                                lipColor: inside == i
                                    ? qc.accentLip
                                    : qc.borderStrong,
                                onPressed: () => setState(() => inside = i),
                                child: Text(
                                  i
                                      ? tr('Үй іші', 'Внутри', 'Inside')
                                      : tr(
                                          'Сыртқы көрініс',
                                          'Снаружи',
                                          'Outside',
                                        ),
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: inside == i ? qc.accentInk : qc.ink,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 14),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(22),
                        child: AnimatedSwitcher(
                          duration: MediaQuery.disableAnimationsOf(context)
                              ? Duration.zero
                              : const Duration(milliseconds: 330),
                          child: inside
                              ? YurtInterior(
                                  active: playing ? -1 : selected,
                                  labels: objects.map((e) => e.$1).toList(),
                                  onSelect: choose,
                                  lit: c.streak > 0,
                                )
                              : AspectRatio(
                                  aspectRatio: 1.5,
                                  child: LayoutBuilder(
                                    builder: (_, box) {
                                      final w = box.maxWidth;
                                      return CustomPaint(
                                        painter: const _SteppeScenePainter(),
                                        child: Stack(
                                          children: [
                                            Positioned(
                                              right: 0,
                                              bottom: 7,
                                              child: TweenAnimationBuilder<double>(
                                                key: ValueKey(shown),
                                                duration:
                                                    MediaQuery.disableAnimationsOf(
                                                      context,
                                                    )
                                                    ? Duration.zero
                                                    : const Duration(
                                                        milliseconds: 650,
                                                      ),
                                                curve: Curves.easeOutCubic,
                                                tween: Tween(begin: 0, end: 1),
                                                builder: (_, v, child) =>
                                                    YurtWidget(
                                                      unlockedParts: shown,
                                                      width: w * .67,
                                                      height: w * .48,
                                                      highlightedPart: shown,
                                                      highlightProgress: v,
                                                      hearthActive:
                                                          c.streak > 0,
                                                    ),
                                              ),
                                            ),
                                            Positioned(
                                              left: 8,
                                              bottom: 10,
                                              child: BarysMascot(
                                                mood: mood,
                                                size: w * .32,
                                              ),
                                            ),
                                            if (shown != parts)
                                              Positioned(
                                                left: 12,
                                                top: 12,
                                                child: Container(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 10,
                                                        vertical: 5,
                                                      ),
                                                  decoration: BoxDecoration(
                                                    color: qc.surface,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          14,
                                                        ),
                                                  ),
                                                  child: Text(
                                                    tr(
                                                      'Үлгі',
                                                      'Предпросмотр',
                                                      'Preview',
                                                    ),
                                                    style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontSize: 12,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (inside) ...[
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: qc.surface,
                            border: Border.all(color: qc.border),
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: [
                              BoxShadow(
                                color: qc.borderStrong,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                playing
                                    ? tr(
                                        'Тап: ${objects[target!].$1}',
                                        'Найди: ${objects[target!].$1}',
                                        'Find: ${objects[target!].$1}',
                                      )
                                    : objects[selected].$1,
                                style: TextStyle(
                                  color: qc.history,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 21,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                playing
                                    ? (missed
                                          ? tr(
                                              'Тағы бір рет байқап көр!',
                                              'Попробуй ещё раз!',
                                              'Try again!',
                                            )
                                          : tr(
                                              'Суреттегі затты бас.',
                                              'Нажми на предмет в юрте.',
                                              'Tap the item in the yurt.',
                                            ))
                                    : objects[selected].$2,
                                style: const TextStyle(
                                  fontSize: 16,
                                  height: 1.4,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                finished
                                    ? tr(
                                        'Жарайсың! 8/8',
                                        'Отлично! 8/8',
                                        'Well done! 8/8',
                                      )
                                    : tr(
                                        'Табылды: ${found.length}/8',
                                        'Найдено: ${found.length}/8',
                                        'Found: ${found.length}/8',
                                      ),
                                style: monoStyle(size: 13, color: qc.accentInk),
                              ),
                              const SizedBox(height: 8),
                              LinearProgressIndicator(
                                value: found.length / 8,
                                color: qc.accent,
                                backgroundColor: qc.surfaceSoft,
                                minHeight: 8,
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        TactileButton(
                          backgroundColor: qc.accent,
                          lipColor: qc.accentLip,
                          onPressed: () => setState(() {
                            if (playing) {
                              target = null;
                            } else {
                              if (finished) {
                                found.clear();
                                order.shuffle();
                              }
                              target = order[found.length];
                            }
                            missed = false;
                          }),
                          child: Text(
                            playing
                                ? tr(
                                    'Үйді зерттеу',
                                    'Осмотреть юрту',
                                    'Explore',
                                  )
                                : tr(
                                    'Ойын · 8 затты тап',
                                    'Игра · Найди 8 предметов',
                                    'Game · Find 8 items',
                                  ),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        if (!playing)
                          Padding(
                            padding: const EdgeInsets.only(top: 14),
                            child: Wrap(
                              spacing: 7,
                              children: [
                                for (final (i, obj) in objects.indexed)
                                  ChoiceChip(
                                    label: Text(obj.$1),
                                    selected: i == selected,
                                    onSelected: (_) => choose(i),
                                  ),
                              ],
                            ),
                          ),
                      ] else ...[
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                tr(
                                  'Киіз үйді құрастыру',
                                  'Сборка юрты',
                                  'Build your yurt',
                                ),
                                style: const TextStyle(
                                  fontSize: 19,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            Text(
                              '$parts / 4',
                              style: monoStyle(size: 16, color: qc.accentInk),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            for (int n = 1; n <= 4; n++)
                              Expanded(
                                child: Container(
                                  height: 8,
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: n <= parts ? qc.accent : qc.border,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        for (final stage in yurtStages) ...[
                          TactileButton(
                            height: 68,
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            backgroundColor: preview == stage.idx
                                ? qc.historySoft
                                : qc.surface,
                            borderColor: preview == stage.idx
                                ? qc.history
                                : qc.border,
                            lipColor: preview == stage.idx
                                ? qc.historyLip
                                : qc.borderStrong,
                            onPressed: () => setState(
                              () => preview = preview == stage.idx
                                  ? null
                                  : stage.idx,
                            ),
                            child: Row(
                              children: [
                                YurtWidget(
                                  unlockedParts: stage.idx,
                                  width: 60,
                                  height: 50,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        stage.name,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      Text(
                                        stage.desc,
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: qc.inkMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(
                                  stage.idx <= parts
                                      ? Icons.check_circle_rounded
                                      : Icons.visibility_outlined,
                                  color: stage.idx <= parts
                                      ? qc.accent
                                      : qc.inkMuted,
                                  size: 20,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                        ],
                        TactileButton(
                          backgroundColor: qc.accent,
                          lipColor: qc.accentLip,
                          onPressed: task,
                          child: Text(
                            parts == 4
                                ? tr('Прогресс', 'Прогресс', 'Progress')
                                : parts == 3
                                ? tr(
                                    'ҰБТ сынама тесті',
                                    'Пробный тест ЕНТ',
                                    'Mock exam',
                                  )
                                : tr(
                                    'Сабақты бастау',
                                    'Начать урок',
                                    'Start lesson',
                                  ),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SteppeScenePainter extends CustomPainter {
  const _SteppeScenePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Soft daylight sky (cool clear sky warming near horizon — zero purple!)
    final skyRect = Rect.fromLTWH(0, 0, w, h);
    canvas.drawRect(
      skyRect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF94D7DA), Color(0xFFE9F0EA), Color(0xFFF6EFE0)],
          stops: [0.0, 0.56, 0.85],
        ).createShader(skyRect),
    );

    // Warm steppe sun
    final sunCenter = Offset(w * 0.78, h * 0.25);
    canvas.drawCircle(
      sunCenter,
      w * 0.14,
      Paint()..color = const Color(0xFFF6C86E).withValues(alpha: 0.25),
    );
    canvas.drawCircle(
      sunCenter,
      w * 0.075,
      Paint()..color = const Color(0xFFF8D27A),
    );

    // Soft calm clouds
    final cloudPaint = Paint()..color = Colors.white.withValues(alpha: 0.65);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.08, h * 0.24, w * 0.22, 12),
        const Radius.circular(8),
      ),
      cloudPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.42, h * 0.19, w * 0.18, 10),
        const Radius.circular(8),
      ),
      cloudPaint,
    );

    // Distant Tien Shan mountain range
    final ridge = Path()
      ..moveTo(0, h * 0.64)
      ..lineTo(w * 0.16, h * 0.48)
      ..lineTo(w * 0.3, h * 0.57)
      ..lineTo(w * 0.5, h * 0.44)
      ..lineTo(w * 0.68, h * 0.56)
      ..lineTo(w * 0.85, h * 0.49)
      ..lineTo(w, h * 0.6)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(ridge, Paint()..color = const Color(0xFF549797));

    final snow = Path()
      ..moveTo(w * .40, h * .505)
      ..lineTo(w * .50, h * .44)
      ..lineTo(w * .60, h * .507)
      ..lineTo(w * .52, h * .485)
      ..lineTo(w * .49, h * .51)
      ..lineTo(w * .47, h * .483)
      ..close();
    canvas.drawPath(snow, Paint()..color = Colors.white);
    // Mid-distance warm steppe hill
    final midHill = Path()
      ..moveTo(0, h * 0.68)
      ..quadraticBezierTo(w * 0.28, h * 0.58, w * 0.58, h * 0.66)
      ..quadraticBezierTo(w * 0.82, h * 0.72, w, h * 0.63)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(midHill, Paint()..color = const Color(0xFFEABA62));

    // Foreground warm meadow steppe ground
    final foreHill = Path()
      ..moveTo(0, h * 0.75)
      ..quadraticBezierTo(w * 0.35, h * 0.69, w * 0.7, h * 0.75)
      ..quadraticBezierTo(w * 0.88, h * 0.78, w, h * 0.73)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(foreHill, Paint()..color = const Color(0xFF80AD67));

    // Subtle ground tufts
    final tuft = Paint()
      ..color = const Color(0xFF417C50)
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    for (final pt in [
      Offset(w * 0.08, h * 0.88),
      Offset(w * 0.9, h * 0.86),
      Offset(w * 0.14, h * 0.92),
    ]) {
      canvas.drawLine(pt, pt + const Offset(-4, -8), tuft);
      canvas.drawLine(pt, pt + const Offset(3, -9), tuft);
    }
  }

  @override
  bool shouldRepaint(covariant _SteppeScenePainter oldDelegate) => false;
}
