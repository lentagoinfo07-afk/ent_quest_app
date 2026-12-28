import '../state/qadam_controller.dart';
import 'i18n.dart';
import 'publications.dart';

class QadamAlert {
  const QadamAlert(
    this.id,
    this.icon,
    this.title,
    this.text, {
    this.source,
    this.campaign,
    this.date,
  });
  final String id, icon, title, text;
  final String? source;
  final Json? campaign;
  final DateTime? date;

  static QadamAlert? fromRow(Json row, String lang) {
    final body = row[lang] as String?;
    if (body == null || body.isEmpty) return null;
    final (icon, kk, ru, en) = switch (row['kind']) {
      'motivation' => ('💬', 'Бүгінгі сөз', 'Слово дня', 'Thought of the day'),
      'lesson' => ('📚', 'Жаңа сабақ', 'Новый урок', 'New lesson'),
      _ => ('📢', 'Әкімшілік', 'Администрация', 'Announcement'),
    };
    return QadamAlert(
      'news-${row['id']}',
      icon,
      AppCopy.tr(lang, kk: kk, ru: ru, en: en),
      body,
      source: row['kind'] == 'lesson' ? row['source'] : null,
      date: DateTime.parse(row['created_at']).toLocal(),
    );
  }
}

String dayKey(DateTime d) => d.toIso8601String().split('T').first;

List<QadamAlert> personalAlerts(QadamController c, DateTime now) {
  final day = DateTime.utc(now.year, now.month, now.day);
  final today = dayKey(day);
  String tr(String kk, String ru, String en) =>
      AppCopy.tr(c.lang, kk: kk, ru: ru, en: en);
  final alerts = <QadamAlert>[];
  final done = c.dailyAnswers[today] ?? 0;
  if (done == 0) {
    alerts.add(
      QadamAlert(
        'daily-$today',
        '🔥',
        tr('Күнделікті дайындық', 'Ежедневная подготовка', 'Daily practice'),
        tr(
          'Бүгінгі сабағың сені күтіп тұр!',
          'Сегодняшний урок ждёт тебя!',
          'Your lesson is waiting for you!',
        ),
      ),
    );
  } else if (done < c.dailyGoal) {
    final left = c.dailyGoal - done;
    alerts.add(
      QadamAlert(
        'goal-$today',
        '🎯',
        tr('Күндік мақсат', 'Цель на день', 'Daily goal'),
        tr(
          'Күндік мақсатыңа жетуге $left сұрақ қалды.',
          'Осталось до цели — $left.',
          'Questions left to reach your goal: $left.',
        ),
      ),
    );
  }
  final exam = DateTime.tryParse('${c.examDate}T00:00:00Z');
  if (exam != null && !exam.isBefore(day)) {
    final n = exam.difference(day).inDays;
    alerts.add(
      QadamAlert(
        'exam-$today-${c.examDate}',
        '⏳',
        tr('ҰБТ', 'ЕНТ', 'UNT'),
        n == 0
            ? tr(
                'Бүгін ҰБТ. Сәттілік!',
                'Сегодня ЕНТ. Удачи!',
                'Good luck on your exam today!',
              )
            : tr(
                'ҰБТ-ға $n күн қалды. Дайындықты жалғастырайық!',
                'Дней до ЕНТ — $n. Продолжим подготовку!',
                '$n days until the UNT. Keep practising!',
              ),
      ),
    );
  }
  if (c.hearts == QadamController.maxHearts &&
      c.restoredAt != null &&
      c.restoredAt!.startsWith(today)) {
    alerts.add(
      QadamAlert(
        'energy-${c.restoredAt}',
        '❤️',
        tr('Энергия', 'Энергия', 'Energy'),
        tr(
          'Жүректерің толық қалпына келді!',
          'Все сердца восстановлены!',
          'Your hearts are full again!',
        ),
      ),
    );
  }
  final total = c.dailyAnswers.values.fold(0, (sum, n) => sum + n);
  if (total >= 100) {
    final milestone = total ~/ 100 * 100;
    alerts.add(
      QadamAlert(
        'badge-$milestone',
        '🏆',
        tr('Жетістік', 'Достижение', 'Milestone'),
        tr(
          '$milestone сұраққа жауап бердің!',
          'Ты ответил на $milestone вопросов!',
          'You answered $milestone questions!',
        ),
      ),
    );
  }
  final errors = c.mistakes.toSet();
  if (errors.isNotEmpty) {
    alerts.add(
      QadamAlert(
        'review-$today',
        '❌',
        tr('Қателер', 'Ошибки', 'Review'),
        tr(
          'Қайталауды қажет ететін ${errors.length} сұрағың бар.',
          'Вопросов для повторения — ${errors.length}.',
          'Questions to review: ${errors.length}.',
        ),
      ),
    );
    final lessons = c.content?.lessons;
    if (lessons != null) {
      int peak = 1;
      String? topic;
      for (final lesson in lessons) {
        final count = lesson.ids.where(errors.contains).length;
        if (count > peak) {
          peak = count;
          topic = lesson.title.of(c.lang);
        }
      }
      if (topic != null) {
        alerts.add(
          QadamAlert(
            'barys-$today',
            '🐆',
            tr('Барыс AI', 'Барыс AI', 'Barys AI'),
            tr(
              '«$topic» тақырыбында $peak қате бар. Бірге талдайық!',
              'Ошибок по теме «$topic» — $peak. Разберём вместе!',
              'Let’s review $peak mistakes in “$topic” together!',
            ),
          ),
        );
      }
    }
  }
  int week(int offset) => List.generate(
    7,
    (i) =>
        c.dailyAnswers[dayKey(day.subtract(Duration(days: offset + i)))] ?? 0,
  ).fold(0, (a, b) => a + b);
  final current = week(0), previous = week(7);
  if (current > 0 &&
      c.dailyAnswers.keys.any(
        (s) => s.compareTo(dayKey(day.subtract(const Duration(days: 6)))) <= 0,
      )) {
    final diff = previous == 0
        ? 0
        : ((current - previous) * 100 / previous).round();
    final change = diff == 0
        ? ''
        : tr(
            ' Алдыңғы аптамен салыстырғанда ${diff > 0 ? '+' : ''}$diff%.',
            ' За неделю ${diff > 0 ? '+' : ''}$diff%.',
            ' ${diff > 0 ? '+' : ''}$diff% vs. the previous week.',
          );
    alerts.add(
      QadamAlert(
        'week-${dayKey(day.subtract(Duration(days: day.weekday - 1)))}',
        '📊',
        tr('Апталық есеп', 'Отчёт за неделю', 'Weekly report'),
        tr(
              'Соңғы 7 күнде $current сұраққа жауап бердің.',
              'Ответов за последние 7 дней — $current.',
              'Questions answered in the last 7 days: $current.',
            ) +
            change,
      ),
    );
  }
  return alerts;
}
