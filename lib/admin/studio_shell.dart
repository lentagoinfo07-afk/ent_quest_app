import 'package:flutter/material.dart';
import '../data/publications.dart';

const ink = Color(0xff142f2a);
const muted = Color(0xff596e68);
const pine = Color(0xff086951);
const lime = Color(0xffd1f58b);
const line = Color(0xffe2e8e4);

class StudioShell extends StatelessWidget {
  const StudioShell({
    super.key,
    required this.tab,
    required this.select,
    required this.reload,
    required this.signOut,
    required this.body,
    this.drafts = 0,
    this.showHeader = false,
  });
  final int tab, drafts;
  final bool showHeader;
  final ValueChanged<int> select;
  final VoidCallback? reload, signOut;
  final Widget body;
  static const pages = [
    ('Обзор', Icons.grid_view_rounded),
    ('Каталог', Icons.menu_book_outlined),
    ('Пользователи', Icons.people_outline_rounded),
    ('Черновики', Icons.edit_note_rounded),
  ];
  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 900;
    const logo = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: lime,
            borderRadius: BorderRadius.all(Radius.circular(10)),
          ),
          child: Padding(
            padding: EdgeInsets.all(6),
            child: Icon(Icons.stairs_rounded, size: 24, color: ink),
          ),
        ),
        SizedBox(width: 10),
        Text(
          'Qadam',
          style: TextStyle(
            fontSize: 21,
            letterSpacing: -.7,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        Text(
          ' Studio',
          style: TextStyle(
            fontSize: 19,
            letterSpacing: -.6,
            color: Color(0xffc8dcd5),
          ),
        ),
      ],
    );
    final actions = [
      IconButton(
        tooltip: 'Обновить',
        onPressed: reload,
        icon: const Icon(Icons.refresh_rounded, size: 21),
      ),
      if (signOut != null)
        IconButton(
          tooltip: 'Выйти',
          onPressed: signOut,
          icon: const Icon(Icons.logout_rounded, size: 20),
        ),
    ];
    return Scaffold(
      backgroundColor: const Color(0xfff5f7f5),
      appBar: wide
          ? null
          : AppBar(
              title: const FittedBox(child: logo),
              backgroundColor: ink,
              foregroundColor: Colors.white,
              actions: actions,
              actionsIconTheme: const IconThemeData(color: Colors.white),
              centerTitle: false,
            ),
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              height: 66,
              indicatorColor: lime,
              backgroundColor: Colors.white,
              selectedIndex: tab,
              onDestinationSelected: select,
              destinations: [
                for (final p in pages)
                  NavigationDestination(
                    icon: Icon(p.$2),
                    label: p.$1 == 'Пользователи' ? 'Люди' : p.$1,
                  ),
              ],
            ),
      body: SafeArea(
        child: Row(
          children: [
            if (wide)
              Container(
                width: 220,
                color: ink,
                padding: const EdgeInsets.fromLTRB(16, 29, 16, 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(left: 5),
                      child: FittedBox(child: logo),
                    ),
                    const SizedBox(height: 36),
                    Expanded(
                      child: ListView(
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(left: 14, bottom: 14),
                            child: Text(
                              'УПРАВЛЕНИЕ',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 1.6,
                                color: Color(0xff99b4aa),
                              ),
                            ),
                          ),
                          for (final (i, p) in pages.indexed)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: Material(
                                borderRadius: BorderRadius.circular(12),
                                color: i == tab ? lime : Colors.transparent,
                                clipBehavior: Clip.antiAlias,
                                child: InkWell(
                                  onTap: () => select(i),
                                  hoverColor: Colors.white12,
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 14,
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          p.$2,
                                          size: 21,
                                          color: i == tab
                                              ? ink
                                              : const Color(0xffc4d6d0),
                                        ),
                                        const SizedBox(width: 13),
                                        Expanded(
                                          child: Text(
                                            p.$1,
                                            style: TextStyle(
                                              color: i == tab
                                                  ? ink
                                                  : Colors.white,
                                              fontSize: 15,
                                              fontWeight: i == tab
                                                  ? FontWeight.w600
                                                  : FontWeight.w400,
                                            ),
                                          ),
                                        ),
                                        if (i == 3 && drafts > 0)
                                          Text(
                                            '$drafts',
                                            style: TextStyle(
                                              color: i == tab ? ink : lime,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (MediaQuery.sizeOf(context).height > 470) ...[
                      const Divider(color: Colors.white24, height: 30),
                      Row(
                        children: [
                          const CircleAvatar(
                            radius: 18,
                            backgroundColor: Color(0xff2e4c43),
                            child: Icon(
                              Icons.admin_panel_settings_outlined,
                              color: lime,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              Publications.local ? 'Демо-режим' : 'Редактор',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          if (signOut != null)
                            IconButton(
                              tooltip: 'Выйти',
                              onPressed: signOut,
                              icon: const Icon(
                                Icons.logout_rounded,
                                color: Colors.white,
                                size: 18,
                              ),
                            ),
                        ],
                      ),
                      if (Publications.local)
                        const Padding(
                          padding: EdgeInsets.only(top: 10),
                          child: Text(
                            'Изменения хранятся в этом браузере',
                            style: TextStyle(
                              color: Color(0xffb2c6bf),
                              fontSize: 12,
                              height: 1.4,
                            ),
                          ),
                        ),
                    ],
                  ],
                ),
              ),
            Expanded(
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1380),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: wide ? 30 : 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(height: wide ? 24 : 12),
                        if (tab != 0 || showHeader) ...[
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  pages[tab].$1,
                                  style: TextStyle(
                                    color: ink,
                                    fontSize: wide ? 32 : 24,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              if (wide) actions.first,
                            ],
                          ),
                          const SizedBox(height: 16),
                        ],
                        Expanded(child: body),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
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
      color: Colors.white,
      border: Border.all(color: const Color(0xffdce6e2)),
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
