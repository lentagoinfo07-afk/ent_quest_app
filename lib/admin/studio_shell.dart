import 'studio_language.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/publications.dart';

const ink = Color(0xff16171b);
const muted = Color(0xff626677);
const pine = Color(0xff414bff);
const lime = pine;
const line = Color(0xffe7e9f1);
const panel = Color(0xffffffff);
const baseColor = Color(0xfff5f7fb);
const selectedTone = Color(0xffe9edff);

class StudioShell extends StatefulWidget {
  const StudioShell({
    super.key,
    required this.tab,
    required this.select,
    required this.reload,
    required this.signOut,
    required this.body,
    this.drafts = 0,
    this.showHeader = false,
    this.subject,
    this.onSubject,
    this.onNotice,
    this.onMotivation,
  });
  final int tab, drafts;
  final bool showHeader;
  final String? subject;
  final ValueChanged<String>? onSubject;
  final ValueChanged<int> select;
  final VoidCallback? reload, signOut, onNotice, onMotivation;
  final Widget body;
  static List<(String, IconData)> pages(BuildContext context) => [
    (context.tr('Обзор', 'Шолу'), Icons.grid_view_rounded),
    ('Каталог', Icons.menu_book_outlined),
    (context.tr('Пользователи', 'Қолданушылар'), Icons.people_outline_rounded),
    (context.tr('Черновики', 'Жобалар'), Icons.edit_note_rounded),
    (context.tr('Аналитика', 'Талдау'), Icons.bar_chart_rounded),
    (
      context.tr('Уведомления', 'Хабарламалар'),
      Icons.notifications_none_rounded,
    ),
  ];
  @override
  State<StudioShell> createState() => _Shell();
}

class _Shell extends State<StudioShell> {
  bool collapsed = false;
  List<(String, IconData, VoidCallback)> get routes => [
    for (final (i, p) in StudioShell.pages(context).indexed)
      (p.$1, p.$2, () => widget.select(i)),
    if (widget.onNotice != null)
      (
        context.tr('Объявления', 'Хабарландырулар'),
        Icons.notifications_none_rounded,
        widget.onNotice!,
      ),
    if (widget.onMotivation != null)
      ('Мотивация', Icons.format_quote_rounded, widget.onMotivation!),
    if (widget.onSubject != null)
      for (final p in [
        (
          context.tr('История Казахстана', 'Қазақстан тарихы'),
          Icons.account_balance_outlined,
          'history',
        ),
        ('Математика', Icons.calculate_outlined, 'math'),
        (
          context.tr('Грамотность чтения', 'Оқу сауаттылығы'),
          Icons.auto_stories_outlined,
          'reading',
        ),
      ])
        (p.$1, p.$2, () => widget.onSubject!(p.$3)),
  ];
  Future<void> search() async {
    final items = routes;
    String filter = '';
    final go = await showDialog<VoidCallback>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, update) {
          final matches = items
              .where((i) => i.$1.toLowerCase().contains(filter))
              .toList();
          return AlertDialog(
            backgroundColor: panel,
            title: TextField(
              autofocus: true,
              style: const TextStyle(color: ink),
              decoration: InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: context.tr('Найти раздел', 'Бөлімді іздеу'),
              ),
              onChanged: (v) => update(() => filter = v.toLowerCase().trim()),
              onSubmitted: (_) {
                if (matches.isNotEmpty) Navigator.pop(ctx, matches.first.$3);
              },
            ),
            content: SizedBox(
              width: 400,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (matches.isEmpty)
                      Text(context.tr('Нет совпадений', 'Сәйкестік жоқ')),
                    for (final i in matches)
                      ListTile(
                        leading: Icon(i.$2, color: pine),
                        title: Text(i.$1),
                        onTap: () => Navigator.pop(ctx, i.$3),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
    if (mounted) go?.call();
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final wide = w >= 980;
    final items = routes;
    final name = StudioShell.pages(context)[widget.tab].$1;
    final demo = Publications.local;
    final identity = demo
        ? context.tr('Локальная версия', 'Жергілікті нұсқа')
        : Publications.db.auth.currentUser?.email ?? 'Qadam Studio';
    const logo = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: Color(0xff121317),
            borderRadius: BorderRadius.all(Radius.circular(12)),
          ),
          child: Padding(
            padding: EdgeInsets.all(8),
            child: Icon(Icons.stairs_rounded, color: panel, size: 25),
          ),
        ),
        SizedBox(width: 11),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Qadam',
              style: TextStyle(
                color: ink,
                fontSize: 19,
                letterSpacing: -.8,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              'Studio',
              style: TextStyle(
                color: muted,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ],
    );
    Widget group(String s) => Padding(
      padding: const EdgeInsets.fromLTRB(12, 23, 4, 7),
      child: Text(
        s,
        style: const TextStyle(
          color: muted,
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.45,
        ),
      ),
    );
    Widget nav(int i) {
      final p = items[i];
      final active =
          (i == widget.tab && (i != 1 || widget.subject == null)) ||
          i >= items.length - 3 &&
              widget.onSubject != null &&
              widget.tab == 1 &&
              widget.subject ==
                  ['history', 'math', 'reading'][i - items.length + 3];
      final c = active ? panel : ink;
      return Padding(
        padding: const EdgeInsets.only(bottom: 3),
        child: Material(
          color: active ? pine : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: p.$3,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  Icon(p.$2, size: 19, color: active ? panel : ink),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Text(
                      p.$1,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: c,
                      ),
                    ),
                  ),
                  if (i == 3 && widget.drafts > 0)
                    Text(
                      '${widget.drafts}',
                      style: const TextStyle(color: pine),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final sidebar = Container(
      width: w >= 1420 ? 225 : 201,
      margin: const EdgeInsets.fromLTRB(16, 16, 0, 16),
      decoration: const BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.all(Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Color(0x0d494273),
            blurRadius: 22,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(23, 18, 10, 5),
            child: Align(
              alignment: Alignment.centerLeft,
              child: FittedBox(fit: BoxFit.scaleDown, child: logo),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 9),
              children: [
                group(context.tr('ГЛАВНОЕ', 'НЕГІЗГІ')),
                nav(0),
                nav(5),
                if (widget.onNotice != null) nav(6),
                if (widget.onMotivation != null)
                  nav(widget.onNotice == null ? 6 : 7),
                nav(4),
                group(context.tr('МАТЕРИАЛЫ', 'МАТЕРИАЛДАР')),
                nav(1),
                nav(3),
                if (widget.onSubject != null) ...[
                  group(context.tr('ПРЕДМЕТЫ', 'ПӘНДЕР')),
                  for (int i = items.length - 3; i < items.length; i++) nav(i),
                ],
                group(context.tr('СООБЩЕСТВО', 'ҚАУЫМДАСТЫҚ')),
                nav(2),
              ],
            ),
          ),
          const Divider(color: line, height: 1),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 19,
                  backgroundColor: selectedTone,
                  child: Text(
                    'Q',
                    style: TextStyle(color: pine, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        demo
                            ? context.tr('Демо-режим', 'Демо режимі')
                            : 'Редактор',
                        style: const TextStyle(
                          color: ink,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        identity,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: muted, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                if (widget.signOut != null)
                  IconButton(
                    onPressed: widget.signOut,
                    tooltip: context.tr('Выйти', 'Шығу'),
                    icon: const Icon(
                      Icons.logout_rounded,
                      color: muted,
                      size: 19,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );

    final top = Padding(
      padding: EdgeInsets.fromLTRB(
        wide ? 20 : 14,
        wide ? 16 : 8,
        wide ? 22 : 12,
        8,
      ),
      child: Row(
        children: [
          if (!wide)
            const Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: FittedBox(fit: BoxFit.scaleDown, child: logo),
              ),
            ),
          if (wide)
            Container(
              width: w > 1300
                  ? 406
                  : w > 1100
                  ? 300
                  : 200,
              height: 39,
              decoration: BoxDecoration(
                color: panel,
                borderRadius: BorderRadius.circular(30),
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(30),
                  onTap: search,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 14),
                    child: Row(
                      children: [
                        Icon(Icons.search, size: 17, color: muted),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            context.tr('Поиск', 'Іздеу'),
                            style: TextStyle(fontSize: 13, color: muted),
                          ),
                        ),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: baseColor,
                            borderRadius: BorderRadius.all(Radius.circular(9)),
                          ),
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            child: Text(
                              'Ctrl K',
                              style: TextStyle(color: muted, fontSize: 11),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            )
          else
            IconButton(
              onPressed: search,
              icon: const Icon(Icons.search, color: ink),
            ),
          if (wide) const Spacer(),
          const StudioLanguageButton(),
          if (!wide && widget.onMotivation != null)
            IconButton(
              onPressed: widget.onMotivation,
              tooltip: 'Мотивация',
              icon: const Icon(Icons.format_quote_rounded, color: ink),
            ),
          if (widget.onNotice != null)
            IconButton(
              onPressed: () => widget.select(5),
              tooltip: context.tr('Уведомления', 'Хабарламалар'),
              icon: const Icon(
                Icons.notifications_none_rounded,
                color: ink,
                size: 22,
              ),
            ),
          if (wide) ...[
            const SizedBox(width: 9),
            const CircleAvatar(
              radius: 18,
              backgroundColor: panel,
              backgroundImage: AssetImage('assets/mascot/barys_greeting.png'),
            ),
            const SizedBox(width: 10),
            SizedBox(
              width: 142,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    demo ? 'Qadam Studio' : identity,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      color: ink,
                    ),
                  ),
                  Text(
                    demo ? context.tr('Демо-режим', 'Демо режимі') : 'Редактор',
                    style: const TextStyle(color: muted, fontSize: 11),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: collapsed
                  ? context.tr('Показать меню', 'Мәзірді көрсету')
                  : context.tr('Свернуть меню', 'Мәзірді жинау'),
              onPressed: () => setState(() => collapsed = !collapsed),
              icon: Icon(
                collapsed ? Icons.menu_open : Icons.view_sidebar_outlined,
                size: 19,
                color: ink,
              ),
            ),
          ] else if (widget.signOut != null)
            IconButton(
              onPressed: widget.signOut,
              icon: const Icon(Icons.logout, color: ink),
            ),
        ],
      ),
    );
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyK, control: true): search,
        const SingleActivator(LogicalKeyboardKey.keyK, meta: true): search,
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          backgroundColor: baseColor,
          bottomNavigationBar: wide
              ? null
              : NavigationBar(
                  height: 66,
                  labelBehavior:
                      NavigationDestinationLabelBehavior.onlyShowSelected,
                  indicatorColor: selectedTone,
                  backgroundColor: panel,
                  selectedIndex: widget.tab,
                  onDestinationSelected: widget.select,
                  destinations: [
                    for (final (i, p) in StudioShell.pages(context).indexed)
                      NavigationDestination(
                        icon: Icon(p.$2, color: widget.tab == i ? pine : muted),
                        label: [
                          context.tr('Обзор', 'Шолу'),
                          'Каталог',
                          context.tr('Люди', 'Адамдар'),
                          context.tr('Записи', 'Жобалар'),
                          context.tr('Данные', 'Деректер'),
                          context.tr('Почта', 'Хаттар'),
                        ][i],
                      ),
                  ],
                ),
          body: DecoratedBox(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xffffe9e9),
                  Color(0xffe9e6f9),
                  Color(0xffc2caff),
                  Color(0xffa7b2fc),
                ],
                stops: [0, .37, .78, 1],
              ),
            ),
            child: SafeArea(
              child: Row(
                children: [
                  if (wide && !collapsed) sidebar,
                  Expanded(
                    child: Column(
                      children: [
                        top,
                        Expanded(
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(
                              wide ? 20 : 14,
                              wide ? 6 : 10,
                              wide ? 20 : 14,
                              0,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (widget.tab != 0 || widget.showHeader) ...[
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          name,
                                          style: heading.copyWith(
                                            fontSize: wide ? 32 : 24,
                                          ),
                                        ),
                                      ),
                                      IconButton(
                                        tooltip: context.tr(
                                          'Обновить',
                                          'Жаңарту',
                                        ),
                                        onPressed: widget.reload,
                                        icon: const Icon(
                                          Icons.refresh,
                                          color: muted,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                ],
                                Expanded(child: widget.body),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class StudioPanel extends StatelessWidget {
  const StudioPanel({super.key, required this.children});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 16),
    decoration: BoxDecoration(
      color: panel,
      border: Border.all(color: line),
      borderRadius: BorderRadius.circular(18),
    ),
    clipBehavior: Clip.antiAlias,
    child: Material(
      color: Colors.transparent,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
    ),
  );
}

const heading = TextStyle(
  color: ink,
  fontSize: 19,
  fontWeight: FontWeight.w700,
);
