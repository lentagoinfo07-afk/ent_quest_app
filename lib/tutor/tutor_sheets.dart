part of 'tutor_screen.dart';

Future<(String, String)?> _pickTopic(
  BuildContext context,
  QadamController c,
  String subject,
  String lang,
) async {
  final kk = lang == 'kk';
  final topics = <(String, String)>[
    for (final lesson in c.content!.lessons)
      if (lesson.subject == subject && lesson.ids.isNotEmpty)
        (lesson.ids.first, lesson.title.of(lang)),
  ];
  if (subject == 'history') {
    final data = jsonDecode(
      await rootBundle.loadString(
        kk ? 'assets/data/history5_kk.json' : 'assets/data/history5.json',
      ),
    );
    for (final item in data['items']) {
      topics.add((
        "h5:${item['number']}",
        "§ ${item['number']} · ${item['title']}",
      ));
    }
  }
  if (!context.mounted || c.mockExamActive) return null;
  return showModalBottomSheet<(String, String)>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    backgroundColor: context.qc.surface,
    showDragHandle: true,
    constraints: BoxConstraints(
      maxWidth: 520,
      maxHeight: MediaQuery.sizeOf(context).height * .84,
    ),
    builder: (sheet) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          AppCopy.subjectFull(lang, subject),
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        const SizedBox(height: 10),
        Flexible(
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: topics.length,
            padding: const EdgeInsets.only(bottom: 26),
            itemBuilder: (context, i) {
              final topic = topics[i];
              return ListTile(
                leading: Icon(
                  topic.$1.startsWith('h5:')
                      ? Icons.menu_book_outlined
                      : Icons.school_outlined,
                  color: context.qc.subjectColor(subject),
                ),
                title: Text(topic.$2),
                subtitle:
                    topic.$1.startsWith('h5:') &&
                        (i == 0 || !topics[i - 1].$1.startsWith('h5:'))
                    ? Text(kk ? '5-сынып' : '5 класс')
                    : null,
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.pop(sheet, topic),
              );
            },
          ),
        ),
      ],
    ),
  );
}

Future<TutorTurn?> _pickThread(
  BuildContext context,
  TutorHistory history,
  String owner,
  bool kk,
) {
  final recent = <String, TutorTurn>{};
  for (final t in history.turns(owner).reversed) {
    recent.putIfAbsent(t.thread, () => t);
  }
  return showModalBottomSheet<TutorTurn>(
    context: context,
    showDragHandle: true,
    useSafeArea: true,
    isScrollControlled: true,
    constraints: BoxConstraints(
      maxWidth: 520,
      maxHeight: MediaQuery.sizeOf(context).height * .80,
    ),
    backgroundColor: context.qc.surface,
    builder: (sheet) => SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 12, 14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        kk ? 'Диалогтар' : 'История чатов',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 20,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        kk
                            ? 'Тек осы құрылғыда сақталады'
                            : 'Только на этом устройстве',
                        style: TextStyle(
                          color: sheet.qc.inkMuted,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                if (recent.isNotEmpty)
                  IconButton(
                    tooltip: kk ? 'Диалогтарды өшіру' : 'Удалить чаты',
                    icon: const Icon(Icons.delete_outline_rounded),
                    onPressed: () async {
                      final clear = await showDialog<bool>(
                        context: sheet,
                        builder: (dialog) => AlertDialog(
                          title: Text(
                            kk
                                ? 'Барлық диалогтарды өшіресің бе?'
                                : 'Удалить все чаты?',
                          ),
                          content: Text(
                            kk
                                ? 'Оқу нәтижелерің сақталады.'
                                : 'Результаты занятий сохранятся.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(dialog, false),
                              child: Text(kk ? 'Болдырмау' : 'Отмена'),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(dialog, true),
                              child: Text(kk ? 'Өшіру' : 'Удалить'),
                            ),
                          ],
                        ),
                      );
                      if (clear == true) {
                        await history.clear(owner);
                        if (sheet.mounted) Navigator.pop(sheet);
                      }
                    },
                  ),
              ],
            ),
          ),
          if (recent.isEmpty)
            Padding(
              padding: const EdgeInsets.all(32),
              child: Text(
                kk ? 'Әзірге диалог жоқ.' : 'Здесь появятся твои диалоги.',
              ),
            )
          else
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final turn in recent.values)
                    ListTile(
                      onTap: () => Navigator.pop(sheet, turn),
                      leading: Icon(
                        Icons.forum_outlined,
                        color: sheet.qc.subjectColor(turn.subject),
                      ),
                      title: Text(
                        turn.question,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        '${AppCopy.subjectShort(kk ? "kk" : "ru", turn.subject)} · ${turn.reply.source ?? turn.reply.text}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                    ),
                ],
              ),
            ),
        ],
      ),
    ),
  );
}
