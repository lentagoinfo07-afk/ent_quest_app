import '../widgets/tactile_widgets.dart';
import '../widgets/yurt_interior.dart';
import 'lesson_screen.dart';
import 'package:flutter/material.dart';
import '../data/i18n.dart';
import '../state/qadam_controller.dart';
import '../theme/qadam_theme.dart';
import '../widgets/barys_mascot.dart';
import '../widgets/hearth_fire.dart';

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
        c.setTab(parts == 3 ? 1 : 3);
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
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: qc.surfaceSoft,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            for (final i in [false, true])
                              Expanded(
                                child: Semantics(
                                  selected: inside == i,
                                  button: true,
                                  child: InkWell(
                                    onTap: () => setState(() => inside = i),
                                    child: AnimatedContainer(
                                      duration: const Duration(
                                        milliseconds: 180,
                                      ),
                                      alignment: Alignment.center,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 12,
                                      ),
                                      decoration: BoxDecoration(
                                        color: inside == i
                                            ? const Color(0xff17483d)
                                            : Colors.transparent,
                                        borderRadius: BorderRadius.circular(13),
                                      ),
                                      child: Text(
                                        i
                                            ? tr('Үй іші', 'Внутри', 'Inside')
                                            : tr(
                                                'Сыртқы көрініс',
                                                'Снаружи',
                                                'Outside',
                                              ),
                                        style: TextStyle(
                                          color: inside == i
                                              ? Colors.white
                                              : qc.inkMuted,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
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
                                      return Stack(
                                        fit: StackFit.expand,
                                        children: [
                                          AnimatedSwitcher(
                                            duration:
                                                MediaQuery.disableAnimationsOf(
                                                  context,
                                                )
                                                ? Duration.zero
                                                : const Duration(
                                                    milliseconds: 320,
                                                  ),
                                            child: _SteppeFrame(
                                              key: ValueKey(shown),
                                              stage: shown,
                                            ),
                                          ),
                                          Positioned(
                                            left: 3,
                                            bottom: 8,
                                            child: BarysMascot(
                                              mood: mood,
                                              size: w * .29,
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
                                                      BorderRadius.circular(14),
                                                ),
                                                child: Text(
                                                  tr(
                                                    'Үлгі',
                                                    'Предпросмотр',
                                                    'Preview',
                                                  ),
                                                  style: const TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 12,
                                                  ),
                                                ),
                                              ),
                                            ),
                                        ],
                                      );
                                    },
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (inside) ...[
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 5),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (!playing)
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        tr(
                                          'Киіз үйдегі заттар',
                                          'Предметы в юрте',
                                          'Inside the yurt',
                                        ),
                                        style: TextStyle(
                                          color: qc.ink,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: tr(
                                        'Алдыңғы',
                                        'Назад',
                                        'Previous',
                                      ),
                                      onPressed: () => choose(
                                        (selected - 1) % objects.length,
                                      ),
                                      icon: const Icon(Icons.chevron_left),
                                    ),
                                    Text('${selected + 1} / ${objects.length}'),
                                    IconButton(
                                      tooltip: tr('Келесі', 'Далее', 'Next'),
                                      onPressed: () => choose(
                                        (selected + 1) % objects.length,
                                      ),
                                      icon: const Icon(Icons.chevron_right),
                                    ),
                                  ],
                                ),
                              Text(
                                playing
                                    ? tr(
                                        'Тап: ${objects[target!].$1}',
                                        'Найди: ${objects[target!].$1}',
                                        'Find: ${objects[target!].$1}',
                                      )
                                    : objects[selected].$1,
                                style: TextStyle(
                                  color: qc.ink,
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
                              if (playing || finished) ...[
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
                                  style: monoStyle(
                                    size: 13,
                                    color: qc.accentInk,
                                  ),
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
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        TactileButton(
                          lipHeight: 0,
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
                                : finished
                                ? tr(
                                    'Қайта ойнау',
                                    'Играть снова',
                                    'Play again',
                                  )
                                : found.isNotEmpty
                                ? tr(
                                    'Ойынды жалғастыру',
                                    'Продолжить игру',
                                    'Resume game',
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
                        for (final stage in yurtStages)
                          Semantics(
                            selected: shown == stage.idx,
                            button: true,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(16),
                              onTap: () => setState(
                                () => preview = preview == stage.idx
                                    ? null
                                    : stage.idx,
                              ),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 9,
                                ),
                                decoration: BoxDecoration(
                                  color: shown == stage.idx
                                      ? qc.historySoft
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Row(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child: SizedBox(
                                        width: 69,
                                        height: 46,
                                        child: _SteppeFrame(stage: stage.idx),
                                      ),
                                    ),
                                    const SizedBox(width: 13),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            stage.name,
                                            style: TextStyle(
                                              fontSize: 17,
                                              fontWeight: FontWeight.w800,
                                              color: shown == stage.idx
                                                  ? qc.history
                                                  : qc.ink,
                                            ),
                                          ),
                                          Text(
                                            stage.desc,
                                            style: TextStyle(
                                              fontSize: 13,
                                              color: qc.inkMuted,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Icon(
                                      stage.idx <= parts
                                          ? Icons.check_circle_rounded
                                          : shown == stage.idx
                                          ? Icons.visibility_rounded
                                          : Icons.chevron_right_rounded,
                                      color: stage.idx <= parts
                                          ? qc.accent
                                          : shown == stage.idx
                                          ? qc.history
                                          : qc.inkMuted,
                                      size: 21,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        const SizedBox(height: 16),
                        TactileButton(
                          lipHeight: 0,
                          backgroundColor: const Color(0xff17483d),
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

class _SteppeFrame extends StatelessWidget {
  const _SteppeFrame({super.key, required this.stage});
  final int stage;
  @override
  Widget build(BuildContext context) => ClipRect(
    child: FractionallySizedBox(
      widthFactor: 2,
      heightFactor: 2,
      alignment: Alignment(stage.isOdd ? -1 : 1, stage <= 2 ? -1 : 1),
      child: Image.asset(
        'assets/steppe.png',
        fit: BoxFit.fill,
        excludeFromSemantics: true,
      ),
    ),
  );
}
