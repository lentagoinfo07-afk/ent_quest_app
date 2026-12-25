class AppCopy {
  static String tr(String lang, {required String kk, required String ru, required String en}) {
    return switch (lang) {
      'kk' => kk,
      'en' => en,
      _ => ru,
    };
  }

  static String subjectShort(String lang, String id) => switch (id) {
    'history' => tr(lang, kk: 'Тарих', ru: 'История', en: 'History'),
    'math' => tr(lang, kk: 'Математика', ru: 'Математика', en: 'Math'),
    _ => tr(lang, kk: 'Оқу', ru: 'Чтение', en: 'Reading'),
  };

  static String subjectFull(String lang, String id) => switch (id) {
    'history' => tr(lang, kk: 'Қазақстан тарихы', ru: 'История Казахстана', en: 'History of Kazakhstan'),
    'math' => tr(lang, kk: 'Математикалық сауаттылық', ru: 'Математическая грамотность', en: 'Mathematical Literacy'),
    _ => tr(lang, kk: 'Оқу сауаттылығы', ru: 'Читательская грамотность', en: 'Reading Literacy'),
  };

  static String ptsShort(String lang, int pts) =>
      tr(lang, kk: '$pts б.', ru: '$pts б.', en: '$pts pts');

  static String lessonNum(String lang, int n) =>
      tr(lang, kk: '$n-сабақ', ru: 'Урок $n', en: 'Lesson $n');

  static List<String> weekLabels(String lang) => switch (lang) {
    'kk' => const ['Дс', 'Сс', 'Ср', 'Бс', 'Жм', 'Сн', 'Жс'],
    'en' => const ['M', 'T', 'W', 'T', 'F', 'S', 'S'],
    _ => const ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'],
  };
}
