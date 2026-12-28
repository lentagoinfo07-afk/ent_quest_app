import 'dart:math';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show FileOptions;
import '../data/publications.dart';
import 'studio_language.dart';
import 'workspace.dart' show caption;
import 'studio_shell.dart';
import 'news_image.dart' if (dart.library.js_interop) 'news_image_web.dart';

class Campaigns extends StatefulWidget {
  const Campaigns({super.key});
  @override
  State<Campaigns> createState() => _CampaignsState();
}

class _CampaignsState extends State<Campaigns> {
  final title = TextEditingController(),
      body = TextEditingController(),
      button = TextEditingController();
  int grade = 0, days = 0, action = -1, request = 0;
  int? total;
  DateTime? planned;
  bool busy = false, failed = false;
  List<Json> history = [];
  (Uint8List, String)? photo;
  String tr(String ru, String kk) => context.tr(ru, kk);
  List<String> get tabs => [
    tr('Главная', 'Басты бет'),
    tr('Тесты', 'Тесттер'),
    'Барыс AI',
    tr('Прогресс', 'Прогресс'),
    tr('Профиль', 'Профиль'),
  ];
  @override
  void initState() {
    super.initState();
    if (!Publications.local) load();
  }

  @override
  void dispose() {
    title.dispose();
    body.dispose();
    button.dispose();
    super.dispose();
  }

  Future<void> load() async {
    final token = ++request;
    setState(() {
      total = null;
      failed = false;
    });
    try {
      final data = await Publications.db.rpc(
        'qadam_campaign_summary',
        params: {'g': grade == 0 ? null : grade, 'd': days == 0 ? null : days},
      );
      if (!mounted || token != request) return;
      setState(() {
        total = data['total'];
        history = List<Json>.from(data['history']);
      });
    } catch (_) {
      if (mounted && token == request) setState(() => failed = true);
    }
  }

  String audience(int? g, int? d) => [
    if ((g ?? 0) > 0) tr('$g класс', '$g-сынып'),
    if ((d ?? 0) > 0) tr('Без занятий от $d дн.', '$d күннен бері оқымаған'),
    if ((g ?? 0) == 0 && (d ?? 0) == 0) tr('Все профили', 'Барлық профиль'),
  ].join(' · ');
  String stamp(DateTime date) {
    final d = date.toLocal();
    String pad(int v) => v.toString().padLeft(2, '0');
    return '${pad(d.day)}.${pad(d.month)}.${d.year} · ${pad(d.hour)}:${pad(d.minute)}';
  }

  Future<void> schedule() async {
    final now = DateTime.now();
    final day = await showDatePicker(
      context: context,
      firstDate: now,
      lastDate: DateTime(now.year + 2, 12, 31),
    );
    if (!mounted || day == null) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(now.add(const Duration(minutes: 15))),
      builder: (ctx, child) => MediaQuery(
        data: MediaQuery.of(ctx).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (!mounted || time == null) return;
    final at = DateTime(day.year, day.month, day.day, time.hour, time.minute);
    if (!at.isAfter(DateTime.now())) {
      toast(tr('Выберите будущее время', 'Алдағы уақытты таңдаңыз'));
      return;
    }
    setState(() => planned = at);
  }

  void toast(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  Future<void> image() async {
    try {
      final file = await pickNewsImage();
      if (mounted && file != null) setState(() => photo = file);
    } catch (_) {
      if (mounted) {
        toast(
          tr(
            'Выберите JPG, PNG или WebP до 3 МБ',
            '3 МБ-қа дейінгі JPG, PNG немесе WebP таңдаңыз',
          ),
        );
      }
    }
  }

  String uuid() {
    final rng = Random.secure();
    return 'xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx'.replaceAllMapped(
      RegExp('[xy]'),
      (m) => (m[0] == 'y' ? 8 + rng.nextInt(4) : rng.nextInt(16)).toRadixString(
        16,
      ),
    );
  }

  Future<bool> confirm(
    String label,
    String text, {
    bool destructive = false,
  }) async =>
      await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(label),
          content: SingleChildScrollView(child: Text(text)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(tr('Назад', 'Артқа')),
            ),
            FilledButton(
              style: destructive
                  ? FilledButton.styleFrom(
                      backgroundColor: const Color(0xffb42332),
                    )
                  : null,
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(label),
            ),
          ],
        ),
      ) ??
      false;

  Future<void> removeCampaign(Json row) async {
    if (busy) return;
    final sent = row['sent_at'] != null;
    final warning = sent
        ? tr(
            'Сообщение исчезнет из истории и уведомлений всех получателей. Статистика открытий тоже удалится. Отменить это действие нельзя.',
            'Хабарлама тарихтан және барлық алушының хабарламаларынан өшеді. Ашылу статистикасы да жойылады. Қалпына келтіру мүмкін емес.',
          )
        : tr(
            'Запись исчезнет из истории. Рассылка не состоится. Отменить это действие нельзя.',
            'Жазба тарихтан өшеді. Хабарлама жіберілмейді. Қалпына келтіру мүмкін емес.',
          );
    if (!await confirm(
          tr('Удалить рассылку', 'Хабарламаны өшіру'),
          '«${row["title"]}»\n\n$warning',
          destructive: true,
        ) ||
        !mounted) {
      return;
    }
    setState(() => busy = true);
    try {
      final query = Publications.db
          .from('qadam_campaigns')
          .delete()
          .eq('id', row['id']);
      // A scheduled send may have run while the confirmation was open.
      final deleted = await (sent ? query : query.isFilter('sent_at', null))
          .select('image_path')
          .maybeSingle();
      if (deleted == null) {
        if (mounted) {
          toast(
            tr(
              'Статус изменился. Проверьте историю.',
              'Күйі өзгерді. Тарихты тексеріңіз.',
            ),
          );
        }
        return;
      }
      if (mounted) {
        setState(() => history.removeWhere((e) => e['id'] == row['id']));
      }
      final image = deleted['image_path'] as String?;
      if (image != null) {
        try {
          await Publications.db.storage.from('qadam-news').remove([image]);
        } catch (_) {
          if (mounted) {
            toast(
              tr(
                'Рассылка удалена, но файл остался в хранилище.',
                'Хабарлама өшті, бірақ сурет қоймада қалды.',
              ),
            );
          }
          return;
        }
      }
      if (mounted) toast(tr('Рассылка удалена', 'Хабарлама өшірілді'));
    } catch (_) {
      if (mounted) {
        toast(
          tr(
            'Не удалось удалить рассылку. Проверьте историю.',
            'Хабарламаны өшіру мүмкін болмады. Тарихты тексеріңіз.',
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => busy = false);
        await load();
      }
    }
  }

  Future<void> cancel(Json row) async {
    if (!await confirm(
          tr('Отменить рассылку', 'Жіберуден бас тарту'),
          row['title'],
        ) ||
        !mounted) {
      return;
    }
    setState(() => busy = true);
    try {
      await Publications.db
          .from('qadam_campaigns')
          .update({'cancelled': true})
          .eq('id', row['id'])
          .select('id')
          .single();
    } catch (_) {
      if (mounted) {
        toast(
          tr(
            'Не удалось отменить. Проверьте статус.',
            'Бас тарту мүмкін болмады. Күйін тексеріңіз.',
          ),
        );
      }
    }
    if (mounted) {
      setState(() => busy = false);
      await load();
    }
  }

  Future<void> send() async {
    if (busy || total == null || total == 0) return;
    final label = planned == null
        ? tr('Отправить', 'Жіберу')
        : tr('Запланировать', 'Жоспарлау');
    if (!await confirm(
          label,
          '${title.text.trim()}\n\n${audience(grade, days)} · $total\n${planned == null ? tr("Сейчас", "Қазір") : stamp(planned!)}',
        ) ||
        !mounted) {
      return;
    }
    if (planned != null && !planned!.isAfter(DateTime.now())) {
      toast(
        tr(
          'Время прошло. Выберите другое время.',
          'Уақыт өтіп кетті. Басқа уақыт таңдаңыз.',
        ),
      );
      return;
    }
    setState(() => busy = true);
    final id = uuid();
    try {
      String? path;
      if (photo case final file?) {
        final ext = file.$2 == 'image/jpeg' ? 'jpg' : file.$2.split('/').last;
        path = '$id.$ext';
        await Publications.db.storage
            .from('qadam-news')
            .uploadBinary(
              path,
              file.$1,
              fileOptions: FileOptions(contentType: file.$2),
            );
      }
      await Publications.db.from('qadam_campaigns').insert({
        'id': id,
        'title': title.text.trim(),
        'body': body.text.trim(),
        if (grade != 0) 'grade': grade,
        if (days != 0) 'inactive_days': days,
        if (planned != null) 'send_at': planned!.toUtc().toIso8601String(),
        'image_path': ?path,
        if (action >= 0) ...{'action': action, 'button': button.text.trim()},
      });
      if (!mounted) return;
      toast(
        planned == null
            ? tr('Уведомление отправлено', 'Хабарлама жіберілді')
            : tr('Отправка запланирована', 'Жіберу жоспарланды'),
      );
      title.clear();
      body.clear();
      button.clear();
      setState(() {
        photo = null;
        planned = null;
        action = -1;
      });
    } catch (_) {
      if (mounted) {
        toast(
          tr(
            'Проверьте историю перед повторной отправкой.',
            'Қайта жібермес бұрын тарихты тексеріңіз.',
          ),
        );
      }
    }
    if (mounted) {
      setState(() => busy = false);
      await load();
    }
  }

  Widget select(
    String label,
    int value,
    Map<int, String> options,
    ValueChanged<int> onChange,
  ) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: DropdownButtonFormField<int>(
      initialValue: value,
      key: ValueKey('$label-$value'),
      isExpanded: true,
      decoration: InputDecoration(labelText: label),
      items: [
        for (final e in options.entries)
          DropdownMenuItem(
            value: e.key,
            child: Text(e.value, overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: (next) {
        if (next != null) onChange(next);
      },
    ),
  );
  Widget input(
    TextEditingController field,
    String label,
    int max, {
    int lines = 1,
  }) => TextField(
    controller: field,
    maxLength: max,
    minLines: lines,
    maxLines: lines == 1 ? 1 : 7,
    onChanged: (_) => setState(() {}),
    decoration: InputDecoration(labelText: label, alignLabelWithHint: true),
  );
  Widget section(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Text(text, style: heading),
  );
  Widget get compose => StudioPanel(
    children: [
      section(tr('Новое уведомление', 'Жаңа хабарлама')),
      input(title, tr('Заголовок', 'Тақырып'), 80),
      input(body, tr('Текст сообщения', 'Хабарлама мәтіні'), 600, lines: 3),
      Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          icon: Icon(
            photo == null ? Icons.add_photo_alternate_outlined : Icons.close,
          ),
          onPressed: photo == null ? image : () => setState(() => photo = null),
          label: Text(
            photo == null
                ? tr(
                    'Добавить изображение · до 3 МБ',
                    'Сурет қосу · 3 МБ дейін',
                  )
                : tr('Убрать изображение', 'Суретті алып тастау'),
          ),
        ),
      ),
      const SizedBox(height: 12),
      select(
        tr('Куда ведёт кнопка', 'Батырма ашатын бөлім'),
        action,
        {-1: tr('Без кнопки', 'Батырмасыз'), ...tabs.asMap()},
        (v) => setState(() {
          action = v;
          button.text = v < 0 ? '' : tabs[v];
        }),
      ),
      if (action >= 0) input(button, tr('Текст кнопки', 'Батырма мәтіні'), 36),
    ],
  );
  Widget get preview => StudioPanel(
    children: [
      section(tr('Предпросмотр', 'Алдын ала көру')),
      Container(
        decoration: BoxDecoration(
          color: baseColor,
          borderRadius: BorderRadius.circular(16),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Row(
              children: [
                Icon(
                  Icons.notifications_active_outlined,
                  color: pine,
                  size: 19,
                ),
                SizedBox(width: 8),
                Text(
                  'Qadam',
                  style: TextStyle(color: pine, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            if (photo case final file?)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.memory(
                    file.$1,
                    height: 150,
                    fit: BoxFit.contain,
                    errorBuilder: (_, e, s) =>
                        const Icon(Icons.broken_image_outlined),
                  ),
                ),
              ),
            const SizedBox(height: 12),
            Text(
              title.text.trim().isEmpty
                  ? tr('Заголовок', 'Тақырып')
                  : title.text.trim(),
              style: heading,
            ),
            const SizedBox(height: 6),
            Text(
              body.text.trim().isEmpty
                  ? tr('Здесь появится ваш текст', 'Мәтін осында көрсетіледі')
                  : body.text.trim(),
              style: const TextStyle(color: muted, height: 1.5),
            ),
            if (action >= 0)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: pine,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      button.text,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: panel,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    ],
  );
  Widget get recipients => StudioPanel(
    children: [
      section(tr('Получатели', 'Алушылар')),
      select(
        tr('Класс', 'Сынып'),
        grade,
        {
          0: tr('Все, включая профили без класса', 'Барлығы, сыныпсыз да'),
          for (int i = 1; i <= 11; i++) i: tr('$i класс', '$i-сынып'),
        },
        (v) {
          grade = v;
          load();
        },
      ),
      select(
        tr('Активность', 'Белсенділік'),
        days,
        {
          0: tr('Любая', 'Барлығы'),
          for (final n in [7, 14, 30]) n: audience(0, n),
        },
        (v) {
          days = v;
          load();
        },
      ),
      if (failed)
        TextButton(
          onPressed: load,
          child: Text(
            tr('Ошибка загрузки · Повторить', 'Жүктеу қатесі · Қайталау'),
          ),
        )
      else if (total == null)
        const LinearProgressIndicator()
      else
        Text(
          tr(
            'Сейчас подходят профилей: $total',
            'Қазір сәйкес келетін профиль саны — $total',
          ),
          style: const TextStyle(fontWeight: FontWeight.bold, color: pine),
        ),
      const Divider(height: 28),
      Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              icon: const Icon(Icons.schedule),
              onPressed: schedule,
              label: Text(
                planned == null
                    ? tr('Выбрать дату и время', 'Күн мен уақытты таңдау')
                    : stamp(planned!),
              ),
            ),
          ),
          if (planned != null)
            IconButton(
              onPressed: () => setState(() => planned = null),
              icon: const Icon(Icons.close),
            ),
        ],
      ),
      if (planned != null)
        Text(
          tr(
            'Время устройства. Состав группы определится при отправке.',
            'Құрылғы уақыты. Алушылар жіберу сәтінде анықталады.',
          ),
          style: caption,
        ),
      const SizedBox(height: 12),
      FilledButton.icon(
        onPressed:
            (total ?? 0) == 0 ||
                title.text.trim().isEmpty ||
                body.text.trim().isEmpty ||
                (action >= 0 && button.text.trim().isEmpty)
            ? null
            : send,
        icon: Icon(
          planned == null ? Icons.send_rounded : Icons.schedule_send_outlined,
        ),
        label: Text(
          planned == null
              ? tr('Отправить сейчас', 'Қазір жіберу')
              : tr('Запланировать', 'Жоспарлау'),
        ),
      ),
    ],
  );
  Widget get log => StudioPanel(
    children: [
      Row(
        children: [
          Expanded(
            child: Text(
              tr('История рассылок', 'Жіберу тарихы'),
              style: heading,
            ),
          ),
          IconButton(onPressed: load, icon: const Icon(Icons.refresh)),
        ],
      ),
      Text(
        tr(
          'Открытия считаются по уникальным профилям, открывшим сообщение в приложении.',
          'Хабарламаны қолданбада ашқан әр профиль бір рет саналады.',
        ),
        style: caption,
      ),
      if (history.isEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Text(tr('Рассылок пока нет', 'Әзірге хабарлама жоқ')),
        ),
      for (final row in history) ...[
        const Divider(height: 26),
        Row(
          children: [
            Expanded(
              child: Text(
                row['title'],
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            TextButton.icon(
              icon: const Icon(Icons.delete_outline_rounded, size: 19),
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xffb42332),
              ),
              onPressed: busy ? null : () => removeCampaign(row),
              label: Text(tr('Удалить', 'Өшіру')),
            ),
          ],
        ),
        Text(
          '${audience(row['grade'], row['inactive_days'])} · ${stamp(DateTime.parse(row['sent_at'] ?? row['send_at']))}',
          style: caption,
        ),
        const SizedBox(height: 8),
        if (row['sent_at'] != null) ...[
          Text(
            tr(
              'Отправлено: ${row["recipients"]}    Открыли: ${row["opens"]}',
              'Жіберілді: ${row["recipients"]}    Ашқан адам: ${row["opens"]}',
            ),
            style: const TextStyle(color: pine, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          LinearProgressIndicator(
            value: row['recipients'] == 0
                ? 0
                : row['opens'] / row['recipients'],
            color: pine,
            backgroundColor: selectedTone,
          ),
        ] else if (row['cancelled'])
          Text(tr('Отменено', 'Бас тартылды'))
        else
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(tr('Запланировано', 'Жоспарланды')),
              TextButton(
                onPressed: () => cancel(row),
                child: Text(tr('Отменить', 'Бас тарту')),
              ),
            ],
          ),
      ],
    ],
  );
  @override
  Widget build(BuildContext context) {
    if (Publications.local) {
      return Center(
        child: Text(
          tr(
            'Для рассылок подключите Supabase',
            'Хабарлама жіберу үшін Supabase қосыңыз',
          ),
        ),
      );
    }
    return LayoutBuilder(
      builder: (ctx, size) => AbsorbPointer(
        absorbing: busy,
        child: ListView(
          children: [
            if (busy) const LinearProgressIndicator(),
            if (size.maxWidth >= 780)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 6,
                    child: Column(children: [compose, preview]),
                  ),
                  const SizedBox(width: 16),
                  Expanded(flex: 5, child: recipients),
                ],
              )
            else ...[
              compose,
              preview,
              recipients,
            ],
            log,
          ],
        ),
      ),
    );
  }
}
