import 'package:csv/csv.dart';

const columns = 'question,A,B,C,D,correct';
String csvTemplate(bool reading) =>
    '\uFEFF$columns,explanation${reading ? ",title,body" : ""}\r\n';

List<Map<String, dynamic>> parseQuestions(
  String source,
  String lesson,
  String subject,
  String lang, {
  required bool kk,
}) {
  source = source
      .replaceFirst(RegExp(r'^\uFEFF'), '')
      .replaceAll('\r\n', '\n')
      .replaceAll('\r', '\n')
      .trim();
  final delimiter = source.split('\n').first.contains(';') ? ';' : ',';
  final rows = CsvToListConverter(
    fieldDelimiter: delimiter,
    eol: '\n',
    shouldParseNumbers: false,
    allowInvalid: false,
  ).convert(source);
  if (rows.isEmpty) throw FormatException(kk ? 'Файл бос' : 'Файл пуст');
  final keys = rows.first
      .map((v) => v.toString().trim().toLowerCase())
      .toList();
  if (keys.toSet().length != keys.length ||
      !keys.toSet().containsAll(columns.toLowerCase().split(','))) {
    throw FormatException(
      kk ? 'Міндетті бағандар — $columns' : 'Обязательные столбцы — $columns',
    );
  }
  final result = <Map<String, dynamic>>[];
  final prefix = '$lesson-${DateTime.now().microsecondsSinceEpoch}';
  for (final (i, row) in rows.indexed.skip(1)) {
    final values = row.map((v) => v.toString().trim()).toList();
    if (values.every((v) => v.isEmpty)) continue;
    Never fail(String ru, String kz) => throw FormatException(
      kk ? '${i + 1}-жол — $kz' : 'Строка ${i + 1} — $ru',
    );
    if (values.length != keys.length) {
      fail('проверьте число столбцов', 'баған санын тексеріңіз');
    }
    final data = Map.fromIterables(keys, values);
    final choices = [
      'a',
      'b',
      'c',
      'd',
    ].map((k) => data[k]!.toLowerCase()).toSet();
    if (data['question']!.isEmpty ||
        choices.contains('') ||
        choices.length != 4) {
      fail(
        'нужны вопрос и четыре разных ответа',
        'сұрақ пен төрт түрлі жауап қажет',
      );
    }
    final correct = [
      'A',
      'B',
      'C',
      'D',
    ].indexOf(data['correct']!.toUpperCase());
    if (correct < 0) {
      fail(
        'correct должен быть A, B, C или D',
        'correct бағанына A, B, C немесе D жазыңыз',
      );
    }
    Map<String, dynamic> field(String key) => {lang: data[key] ?? ''};
    result.add({
      'id': '$prefix-$i',
      'subject': subject,
      'prompt': field('question'),
      'options': [
        for (final k in ['a', 'b', 'c', 'd']) field(k),
      ],
      'correctIndex': correct,
      'explanation': field('explanation'),
      if (subject == 'math') ...{'_level': 'A', '_domain': '1'},
      if (subject == 'reading')
        'context': {'title': field('title'), 'body': field('body')},
    });
  }
  if (result.isEmpty) {
    throw FormatException(kk ? 'Сұрақ табылмады' : 'Нет вопросов');
  }
  return result;
}
