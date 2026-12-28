import 'package:ent_quest_app/admin/studio_language.dart';
import 'package:ent_quest_app/admin/catalog.dart';
import 'package:ent_quest_app/admin/students.dart';
import 'package:ent_quest_app/admin/charts.dart';
import 'package:ent_quest_app/admin/landscape.dart';
import 'package:ent_quest_app/admin/history_editor.dart';
import 'package:ent_quest_app/admin/lesson_editor.dart';
import 'package:ent_quest_app/data/history_topics.dart';
import 'package:ent_quest_app/admin/overview.dart';
import 'package:ent_quest_app/admin/studio_shell.dart';
import 'package:ent_quest_app/data/publications.dart';
import 'package:ent_quest_app/data/repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late ContentBundle course;
  setUpAll(() async {
    course = await ContentRepository.load();
  });

  test('Publishing lesson media preserves UNT question metadata', () async {
    final base = await Publications.index({});
    for (final subject in ['math', 'reading']) {
      final section = course.forSubject(subject).first;
      final lesson = section.lessons.first;
      dynamic entry(Json data) => (data['sections'] as List)
          .firstWhere((s) => s['id'] == section.id)['lessons']
          .first;
      final result = await Publications.index({
        lesson.id: {
          'section': section.id,
          'questions': await lesson.rawQuestions(),
          'media': {
            'ru': {'description': 'Обновление'},
          },
        },
      });
      expect(entry(result)['media']['ru']['description'], 'Обновление');
      for (final field in ['ids', 'levels', 'domains', 'passages']) {
        expect(entry(result)[field], entry(base)[field]);
      }
    }
  });

  test(
    'History publications update both books and the UNT passage without duplicate questions',
    () async {
      final ru = (await historyBook(course, false))['items'] as List;
      final kk = (await historyBook(course, true))['items'] as List;
      final Json changes = {};
      for (final ref in course.historyCases) {
        final n = ref.id.substring('history-case-'.length);
        final r = ru.firstWhere((t) => t['number'] == n);
        final k = kk.firstWhere((t) => t['number'] == n);
        final patch = historyDraft(r, k, null, ref.ids.toSet());
        expect(patch['questions'].length + 7, r['quiz'].length);
        changes[historyMediaId(n)] = patch;
      }
      final ref = course.historyCases.first;
      final qs = await ref.rawQuestions();
      changes[ref.id] = {
        'title': qs.first['context']['title'],
        'passage': {'ru': 'Новый текст', 'kk': 'Мәтін', 'en': 'Text'},
        'questions': qs,
      };
      changes[historyMediaId(
            ru.first['number'],
          )]['questions'][0]['prompt']['ru'] =
          'Новый вопрос';
      final updated = await Publications.bundle(changes);
      final after = (await historyBook(updated, false))['items'] as List;
      final kaz = (await historyBook(updated, true))['items'] as List;
      expect(after.first['quiz'].first['prompt'], 'Новый вопрос');
      expect(
        (await updated.historyCases.first.load())
            .questions
            .first
            .context!
            .body
            .ru,
        'Новый текст',
      );
      for (final (i, t) in after.indexed) {
        expect(t['quiz'].length, ru[i]['quiz'].length);
        for (final (j, q) in (kaz[i]['quiz'] as List).indexed) {
          expect(q['correct'], kk[i]['quiz'][j]['correct']);
        }
      }
    },
  );

  for (final subject in ['history', 'math', 'reading']) {
    testWidgets('Edit $subject video, add a question and select the answer', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 800);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final Json draft = {
        'title': <String, dynamic>{},
        'media': <String, dynamic>{},
        'questions': [],
      };
      await tester.pumpWidget(
        MaterialApp(
          home: LessonEditor(id: 'course-new', subject: subject, draft: draft),
        ),
      );
      await tester.enterText(
        find.byType(TextFormField).at(1),
        'https://example.org/video.mp4',
      );
      await tester.tap(find.byTooltip('Добавить вопрос'));
      await tester.pumpAndSettle();
      expect(draft['media']['ru']['video'], 'https://example.org/video.mp4');
      final answer = find.byTooltip('Правильный ответ · 2');
      await tester.ensureVisible(answer);
      await tester.pumpAndSettle();
      await tester.tap(answer);
      await tester.pumpAndSettle();
      expect(draft['questions'].single['correctIndex'], 1);
      await tester.tap(find.text('Материал'));
      await tester.pumpAndSettle();
      expect(find.text('Материалы урока').hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
  for (final width in [360.0, 1280.0]) {
    testWidgets('Profile lookup by name and phone at $width', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 860);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: Students(students: demoStudents, demo: true)),
        ),
      );
      await tester.enterText(find.byType(TextField), 'Омарова айдана');
      await tester.pumpAndSettle();
      expect(find.text('Найдено · 1'), findsOneWidget);
      await tester.enterText(find.byType(TextField), '8 (000) 000-00-02');
      await tester.pumpAndSettle();
      await tester.tap(find.text('+7 (000) 000-00-02'));
      await tester.pumpAndSettle();
      expect(find.text('Демо-профиль'), findsOneWidget);
      expect(find.text('Данияр Нурланов'), findsWidgets);
      expect(find.text('Астана'), findsWidgets);
      expect(find.text('Класс'), findsOneWidget);
      expect(find.text('10'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }
  testWidgets('Save unfinished lesson as a draft without publishing', (
    tester,
  ) async {
    Json? saved;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (ctx) => TextButton(
            onPressed: () async {
              saved = await Navigator.push<Json>(
                ctx,
                MaterialPageRoute(
                  builder: (_) => LessonEditor(
                    id: 'course-new',
                    subject: 'math',
                    draft: {
                      'title': <String, dynamic>{},
                      'media': <String, dynamic>{},
                      'questions': [],
                    },
                  ),
                ),
              );
            },
            child: const Text('Open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.save_outlined));
    await tester.pumpAndSettle();
    expect(saved?['_draft'], true);
  });

  testWidgets(
    'Dashboard counts cases, switches metrics, filters sections and publishes a notice',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1320, 960);
      addTearDown(tester.view.reset);
      final message = TextEditingController();
      addTearDown(message.dispose);
      String? sent;
      var visited = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Overview(
              catalog: course,
              students: const [
                {'completed': 3},
                {'completed': 0},
              ],
              message: message,
              open: (_) {},
              viewStudents: () => visited = true,
              announce: (text) => sent = text,
            ),
          ),
        ),
      );
      await tester.tap(find.text('14 дней'));
      await tester.pumpAndSettle();
      expect(find.text('За 14 дн.'), findsOneWidget);
      await tester.tap(find.text('Регистрации'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final ring = find.byType(Distribution);
      expect(
        find.descendant(
          of: ring,
          matching: find.text(number(course.byQuestion.length)),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: ring, matching: find.text(number(2000))),
        findsOneWidget,
      );
      await tester.ensureVisible(ring);
      await tester.tap(find.descendant(of: ring, matching: find.text('Уроки')));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: ring,
          matching: find.text(number(course.lessons.length)),
        ),
        findsOneWidget,
      );
      await tester.ensureVisible(find.byTooltip('Выбрать предмет'));
      await tester.tap(find.byTooltip('Выбрать предмет'));
      await tester.pumpAndSettle();
      await tester.tap(
        find
            .text(course.subjects.firstWhere((s) => s.id == 'math').title.ru)
            .last,
      );
      await tester.pumpAndSettle();
      expect(find.text('В уроках · ${number(1000)}'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      expect(
        tester
            .widget<LinearProgressIndicator>(
              find.byType(LinearProgressIndicator),
            )
            .value,
        .5,
      );
      await tester.ensureVisible(find.text('К списку'));
      await tester.tap(find.text('К списку'));
      expect(visited, isTrue);
      await tester.ensureVisible(find.text('Объявление'));
      await tester.tap(find.text('Объявление'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '  Новый урок  ');
      await tester.pump();
      await tester.tap(find.text('Опубликовать'));
      await tester.pumpAndSettle();
      expect(sent, 'Новый урок');
    },
  );

  for (final width in [360.0, 980.0, 1280.0]) {
    testWidgets('Studio opens math from overview at $width', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 800);
      addTearDown(tester.view.reset);
      final message = TextEditingController();
      addTearDown(message.dispose);
      String? selected;
      Widget shell(Widget body) => StudioLanguage(
        child: MaterialApp(
          home: StudioShell(
            tab: selected == null ? 0 : 1,
            select: (_) {},
            reload: () {},
            signOut: null,
            body: body,
          ),
        ),
      );
      await tester.pumpWidget(
        shell(
          Overview(
            catalog: course,
            students: const [],
            message: message,
            create: () => selected = 'create',
            open: (s) => selected = s,
            announce: (_) {},
          ),
        ),
      );

      await tester.tap(find.byType(StudioLanguageButton));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Қазақша'));
      await tester.pumpAndSettle();
      expect(find.text('Қош келдіңіз!'), findsOneWidget);
      expect(find.text('Сабақ құру'), findsOneWidget);
      expect(find.text('7 күн'), findsOneWidget);
      await tester.tap(find.byType(StudioLanguageButton));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Русский'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Создать урок'));
      await tester.pumpAndSettle();
      expect(selected, 'create');
      selected = null;
      final math = find.byIcon(Icons.calculate_rounded);
      await tester.ensureVisible(math);
      await tester.tap(math);
      expect(selected, 'math');
      await tester.pumpWidget(
        shell(
          Catalog(
            base: course,
            catalog: course,
            entries: {},
            initialSubject: selected,
            edit: (_, [lesson]) {},
            hide: (_, _) {},
            restore: (_, _) {},
            history: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.text(course.forSubject('math').first.title.ru),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
  }
}
