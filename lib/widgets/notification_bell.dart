import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/app_config.dart';
import '../data/alerts.dart';
import '../data/i18n.dart';
import '../data/publications.dart';
import '../screens/lesson_screen.dart';
import '../screens/review_screen.dart';
import '../state/qadam_controller.dart';
import '../theme/qadam_theme.dart';

class NotificationBell extends StatefulWidget {
  const NotificationBell({super.key, required this.controller});
  final QadamController controller;
  @override
  State<NotificationBell> createState() => _NotificationBellState();
}

class _NotificationBellState extends State<NotificationBell>
    with WidgetsBindingObserver {
  QadamController get c => widget.controller;
  String tr(String kk, String ru, String en) =>
      AppCopy.tr(c.lang, kk: kk, ru: ru, en: en);
  late final key = '${Publications.cache}.inbox.${c.tutorOwner}';
  final read = <String>{};
  final revision = ValueNotifier(0);
  List<Json> news = [];
  List<QadamAlert> mail = [];
  StreamSubscription<List<Json>>? mailbox;
  Timer? mailRetry;
  int version = 0;

  void subscribeMail() {
    mailRetry?.cancel();
    mailbox?.cancel();
    version++;
    if (!c.supabase.isSignedIn) return;
    mailbox = Publications.db
        .from('qadam_mail')
        .stream(primaryKey: ['user_id', 'campaign_id'])
        .eq('user_id', c.tutorOwner)
        .order('delivered_at', ascending: false)
        .limit(50)
        .listen(
          loadMail,
          onError: (Object error) {
            if (!mounted) return;
            mailRetry = Timer(const Duration(minutes: 1), subscribeMail);
          },
          cancelOnError: true,
        );
  }

  Future<void> loadMail(List<Json> rows) async {
    final generation = ++version;
    try {
      final ids = rows.map((r) => r['campaign_id'] as String).toList();
      final messages = ids.isEmpty
          ? <Json>[]
          : await Publications.db
                .from('qadam_campaigns')
                .select('id,title,body,image_path,button,action')
                .inFilter('id', ids);
      if (!mounted || generation != version) return;
      final byId = {for (final m in messages) m['id']: m};
      mail = [
        for (final row in rows)
          if (byId[row['campaign_id']] case final m?)
            QadamAlert(
              'mail-${m['id']}',
              '📢',
              m['title'],
              m['body'],
              campaign: m,
              date: DateTime.parse(row['delivered_at']).toLocal(),
            ),
      ];
      for (final row in rows) {
        if (row['opened'] == true) read.add('mail-${row['campaign_id']}');
      }
      refresh();
    } catch (_) {
      if (!mounted || generation != version) return;
      mailRetry?.cancel();
      mailRetry = Timer(const Duration(seconds: 30), subscribeMail);
    }
  }

  Future<void> showMail(BuildContext ctx, Json m) async {
    final img = m['image_path'] as String?;
    final download = img == null
        ? null
        : Publications.db.storage.from('qadam-news').download(img);
    final result = showDialog<int>(
      context: ctx,
      builder: (dialog) => AlertDialog(
        title: Text(m['title']),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (download != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: FutureBuilder<Uint8List>(
                    future: download,
                    builder: (_, snap) {
                      if (snap.hasError) {
                        return const Icon(Icons.broken_image_outlined);
                      }
                      if (!snap.hasData) return const LinearProgressIndicator();
                      return ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.memory(
                          snap.data!,
                          fit: BoxFit.contain,
                          errorBuilder: (_, error, stack) =>
                              const Icon(Icons.broken_image_outlined),
                        ),
                      );
                    },
                  ),
                ),
              Text(m['body'], style: const TextStyle(height: 1.5)),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog),
            child: Text(tr('Жабу', 'Закрыть', 'Close')),
          ),
          if (m['action'] != null)
            FilledButton(
              onPressed: () => Navigator.pop(dialog, m['action']),
              child: Text(m['button']),
            ),
        ],
      ),
    );
    unawaited(recordOpen(m['id']));
    final action = await result;
    if (action != null && mounted && ctx.mounted) {
      Navigator.pop(ctx);
      c.setTab(action);
    }
  }

  Future<void> recordOpen(String id) async {
    try {
      await Publications.db
          .from('qadam_mail')
          .update({'opened': true})
          .eq('user_id', c.tutorOwner)
          .eq('campaign_id', id)
          .eq('opened', false);
    } catch (_) {
      // Reading a cached message should still work without connectivity.
    }
  }

  StreamSubscription<List<Json>>? sub;
  Timer? midnight, retry;
  bool failed = false;
  static const platform = MethodChannel('qadam/notifications');
  bool get android =>
      !kIsWeb &&
      defaultTargetPlatform == TargetPlatform.android &&
      !Publications.local;
  bool enabled = false;
  late String language = c.lang;
  Future<void> native(String action) async {
    if (!android) return;
    try {
      final result = await platform.invokeMethod<bool>(action, {
        'lang': c.lang,
        'url': AppConfig.supabaseUrl,
        'key': AppConfig.supabaseAnonKey,
        'cursor': news.firstOrNull?['id'] ?? 0,
      });
      if (mounted) {
        enabled = result == true;
        refresh();
      }
    } on PlatformException {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              tr(
                'Телефон баптауларынан хабарламаларға рұқсат бер.',
                'Разрешите уведомления в настройках телефона.',
                'Allow notifications in device settings.',
              ),
            ),
          ),
        );
      }
    }
  }

  void refresh() {
    if (!mounted) return;
    setState(() {});
    revision.value++;
  }

  void scheduleDay() {
    final now = DateTime.now();
    midnight?.cancel();
    midnight = Timer(
      DateTime(now.year, now.month, now.day + 1).difference(now),
      () {
        refresh();
        scheduleDay();
      },
    );
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    scheduleDay();
    loadRead();
    connect();
    native('status');
  }

  @override
  void didUpdateWidget(NotificationBell old) {
    super.didUpdateWidget(old);
    if (language != c.lang) {
      language = c.lang;
      native('status');
    }
  }

  Future<void> loadRead() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    read.addAll(prefs.getStringList(key) ?? []);
    refresh();
  }

  void connect() {
    if (Publications.local) return;
    retry?.cancel();
    subscribeMail();
    sub?.cancel();
    sub = Publications.db
        .from('qadam_notifications')
        .stream(primaryKey: ['id'])
        .order('id', ascending: false)
        .limit(50)
        .listen(
          (rows) {
            if (!mounted) return;
            final changed = rows
                .where((r) => !news.any((v) => v['id'] == r['id']))
                .toList();
            if (changed.any((r) => r['kind'] == 'motivation')) {
              unawaited(c.refreshMotivation());
            }
            if (changed.any((r) => r['kind'] != 'motivation')) {
              unawaited(c.refreshCatalog());
            }
            news = rows;
            failed = false;
            refresh();
          },
          onError: (Object e) {
            if (!mounted) return;
            failed = true;
            refresh();
            retry?.cancel();
            retry = Timer(const Duration(minutes: 1), connect);
          },
          cancelOnError: true,
        );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      scheduleDay();
      connect();
      native('status');
      refresh();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    midnight?.cancel();
    retry?.cancel();
    sub?.cancel();
    mailbox?.cancel();
    mailRetry?.cancel();
    revision.dispose();
    super.dispose();
  }

  List<QadamAlert> get items => [
    ...mail,
    ...news.map((r) => QadamAlert.fromRow(r, c.lang)).whereType<QadamAlert>(),
    ...personalAlerts(c, DateTime.now()),
  ];
  Future<void> mark(Iterable<QadamAlert> alerts) async {
    read.addAll(alerts.map((a) => a.id));
    if (read.length > 250) {
      read.removeAll(read.take(read.length - 250).toList());
    }
    refresh();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(key, read.toList());
    if (mounted &&
        items
            .where((a) => a.id.startsWith('news-'))
            .every((a) => read.contains(a.id))) {
      await native('seen');
    }
  }

  Future<void> open() async {
    final selected = await showModalBottomSheet<QadamAlert>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      constraints: const BoxConstraints(maxWidth: 520),
      builder: (ctx) => ValueListenableBuilder(
        valueListenable: revision,
        builder: (_, v, child) {
          final list = items;
          final unread = list.where((a) => !read.contains(a.id)).toList();
          return SizedBox(
            height: MediaQuery.sizeOf(ctx).height * .78,
            child: SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            tr('Хабарламалар', 'Уведомления', 'Notifications'),
                            style: const TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: tr(
                            'Барлығын оқылды деп белгілеу',
                            'Прочитать все',
                            'Mark all as read',
                          ),
                          onPressed: unread.isEmpty ? null : () => mark(unread),
                          icon: const Icon(Icons.done_all_rounded),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(14, 6, 14, 18),
                      children: [
                        if (failed)
                          TextButton.icon(
                            onPressed: connect,
                            icon: const Icon(Icons.refresh),
                            label: Text(
                              tr(
                                'Жаңалықтарды қайта жүктеу',
                                'Повторить загрузку новостей',
                                'Retry loading news',
                              ),
                            ),
                          ),
                        for (final a in [
                          ...unread,
                          ...list.where((a) => read.contains(a.id)),
                        ])
                          _AlertTile(
                            alert: a,
                            unread: !read.contains(a.id),
                            onTap: () {
                              mark([a]);
                              if (a.campaign case final m?) {
                                showMail(ctx, m);
                                return;
                              }
                              if (a.source != null ||
                                  RegExp(
                                    r'^(review|barys|week|daily|goal|exam)-',
                                  ).hasMatch(a.id)) {
                                Navigator.pop(ctx, a);
                              }
                            },
                          ),
                        if (list.isEmpty)
                          Padding(
                            padding: const EdgeInsets.all(24),
                            child: Text(
                              tr(
                                'Әзірге хабарлама жоқ',
                                'Уведомлений пока нет',
                                'No updates yet',
                              ),
                            ),
                          ),
                        const Divider(),
                        ListTile(
                          leading: const Icon(Icons.event_outlined),
                          title: Text(tr('ҰБТ күні', 'Дата ЕНТ', 'UNT date')),
                          subtitle: Text(
                            c.examDate ??
                                tr(
                                  'Күнді таңда',
                                  'Выберите дату',
                                  'Choose a date',
                                ),
                          ),
                          trailing: c.examDate == null
                              ? null
                              : IconButton(
                                  icon: const Icon(Icons.close),
                                  onPressed: () {
                                    c.setExamDate(null);
                                    refresh();
                                  },
                                ),
                          onTap: () async {
                            final now = DateTime.now();
                            final date = await showDatePicker(
                              context: ctx,
                              firstDate: now,
                              lastDate: DateTime(now.year + 5, 12, 31),
                            );
                            if (mounted && date != null) {
                              c.setExamDate(date);
                              refresh();
                            }
                          },
                        ),
                        if (android)
                          SwitchListTile(
                            value: enabled,
                            onChanged: (on) =>
                                native(on ? 'enable' : 'disable'),
                            title: Text(
                              tr(
                                'Телефонға хабарлама алу',
                                'Уведомления на телефоне',
                                'Phone notifications',
                              ),
                            ),
                            subtitle: Text(
                              tr(
                                'Бүгінгі сөз, сабақтар және жаңалықтар',
                                'Слово дня, уроки и новости',
                                'Thought of the day, lessons and news',
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
    if (!mounted || selected == null) return;
    if (selected.source != null) {
      await c.refreshCatalog();
      if (!mounted) return;
      final lesson = c.content?.lessons
          .where((l) => l.id == selected.source)
          .firstOrNull;
      if (lesson != null) {
        c.setSubject(lesson.subject);
        await openLesson(context, c, lesson);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              tr(
                'Сабақ қазір қолжетімсіз',
                'Урок пока недоступен',
                'Lesson unavailable',
              ),
            ),
          ),
        );
      }
    } else if (selected.id.startsWith('review-')) {
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ReviewScreen(controller: c)),
      );
    } else if (selected.id.startsWith('barys-')) {
      c.setTab(2);
    } else if (selected.id.startsWith('week-')) {
      c.setTab(3);
    } else if (selected.id.startsWith('exam-')) {
      c.setTab(1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final n = items.where((a) => !read.contains(a.id)).length;
    return IconButton(
      onPressed: open,
      tooltip: tr('Хабарламалар', 'Уведомления', 'Notifications'),
      icon: Badge.count(
        count: n,
        isLabelVisible: n > 0,
        child: Icon(Icons.notifications_none_rounded, color: context.qc.ink),
      ),
    );
  }
}

class _AlertTile extends StatelessWidget {
  const _AlertTile({
    required this.alert,
    required this.unread,
    required this.onTap,
  });
  final QadamAlert alert;
  final bool unread;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final qc = context.qc;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: unread ? qc.accent.withValues(alpha: .09) : qc.surface,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(alert.icon, style: const TextStyle(fontSize: 21)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              alert.title,
                              style: TextStyle(
                                color: qc.ink,
                                fontWeight: FontWeight.w700,
                                fontSize: 16,
                              ),
                            ),
                          ),
                          if (unread)
                            CircleAvatar(radius: 4, backgroundColor: qc.accent),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        alert.text,
                        maxLines: alert.campaign == null ? null : 2,
                        overflow: alert.campaign == null
                            ? null
                            : TextOverflow.ellipsis,
                        style: TextStyle(height: 1.4, color: qc.ink),
                      ),
                      if (alert.campaign != null)
                        const Align(
                          alignment: Alignment.centerRight,
                          child: Icon(Icons.arrow_forward_rounded, size: 18),
                        ),
                      if (alert.date case final d?)
                        Text(
                          '${d.day}.${d.month.toString().padLeft(2, "0")} · ${d.hour}:${d.minute.toString().padLeft(2, "0")}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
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
