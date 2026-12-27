import 'package:flutter/material.dart';
import '../data/i18n.dart';
import 'barys_mascot.dart';

class ScoreHero extends StatelessWidget {
  const ScoreHero({
    super.key,
    required this.lang,
    required this.label,
    required this.title,
    required this.correct,
    required this.total,
    required this.color,
    required this.deep,
  });
  final String lang, label, title;
  final int correct, total;
  final Color color, deep;
  @override
  Widget build(BuildContext context) {
    final ratio = total == 0 ? 0.0 : correct / total;
    final perfect = correct == total;
    String tr(String kk, String ru, String en) =>
        AppCopy.tr(lang, kk: kk, ru: ru, en: en);
    final motion = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 700);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [color, deep],
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(
                Icons.auto_stories_rounded,
                size: 18,
                color: Colors.white,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: SizedBox.square(
                    dimension: 130,
                    child: TweenAnimationBuilder<double>(
                      duration: motion,
                      curve: Curves.easeOutCubic,
                      tween: Tween(begin: 0, end: ratio),
                      builder: (_, v, child) => Stack(
                        alignment: Alignment.center,
                        children: [
                          Positioned.fill(
                            child: Padding(
                              padding: const EdgeInsets.all(5),
                              child: CircularProgressIndicator(
                                value: v,
                                strokeWidth: 9,
                                strokeCap: StrokeCap.round,
                                backgroundColor: Colors.white24,
                                color: const Color(0xffffdf87),
                              ),
                            ),
                          ),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '${(100 * v).round()}%',
                                style: const TextStyle(
                                  fontSize: 30,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                '$correct / $total',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: BarysMascot(
                    mood: perfect ? BarysMood.celebrating : BarysMood.greeting,
                    size: 132,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            perfect
                ? tr('Жарайсың!', 'Отличная работа!', 'Excellent!')
                : correct == 0
                ? tr(
                    'Тағы бір рет байқап көр',
                    'Попробуй ещё раз',
                    'Give it another try',
                  )
                : tr('Жақсы қадам!', 'Хорошее начало!', 'Good progress!'),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}
