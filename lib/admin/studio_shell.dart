import 'package:flutter/material.dart';
import '../data/publications.dart';

const ink = Color(0xff123b34);
const muted = Color(0xff526963);

class StudioShell extends StatelessWidget {
  const StudioShell({
    super.key,
    required this.tab,
    required this.select,
    required this.reload,
    required this.signOut,
    required this.body,
  });
  final int tab;
  final ValueChanged<int> select;
  final VoidCallback? reload, signOut;
  final Widget body;
  static const pages = [
    ('Обзор', Icons.space_dashboard_outlined),
    ('Каталог', Icons.menu_book_rounded),
    ('Ученики', Icons.people_outline_rounded),
    ('Черновики', Icons.edit_note_rounded),
  ];
  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 840;
    final actions = [
      IconButton(
        tooltip: 'Обновить',
        onPressed: reload,
        icon: const Icon(Icons.refresh_rounded),
      ),
      if (signOut != null)
        IconButton(
          tooltip: 'Выйти',
          onPressed: signOut,
          icon: const Icon(Icons.logout_rounded),
        ),
    ];
    return Scaffold(
      appBar: wide
          ? null
          : AppBar(title: const Text('Qadam Studio'), actions: actions),
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              selectedIndex: tab,
              onDestinationSelected: select,
              destinations: [
                for (final p in pages)
                  NavigationDestination(icon: Icon(p.$2), label: p.$1),
              ],
            ),
      body: SafeArea(
        child: Row(
          children: [
            if (wide)
              Container(
                width: 226,
                color: ink,
                padding: const EdgeInsets.fromLTRB(15, 26, 15, 18),
                child: Column(
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.stairs_rounded,
                          color: Color(0xffc6f695),
                          size: 34,
                        ),
                        SizedBox(width: 8),
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              'Qadam Studio',
                              style: TextStyle(
                                fontSize: 21,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 38),
                    Expanded(
                      child: ListView(
                        children: [
                          for (final (i, p) in pages.indexed)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 7),
                              child: Material(
                                color: i == tab
                                    ? const Color(0xffcef7a2)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(14),
                                child: ListTile(
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  leading: Icon(p.$2),
                                  iconColor: i == tab ? ink : Colors.white70,
                                  textColor: i == tab ? ink : Colors.white,
                                  title: Text(
                                    p.$1,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  onTap: () => select(i),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (MediaQuery.sizeOf(context).height > 540)
                      Image.asset(
                        'assets/mascot/barys_greeting.png',
                        height: 124,
                      ),
                  ],
                ),
              ),
            Expanded(
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1140),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: wide ? 32 : 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(height: wide ? 28 : 10),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                pages[tab].$1,
                                style: TextStyle(
                                  color: ink,
                                  fontWeight: FontWeight.w700,
                                  fontSize: wide ? 34 : 26,
                                ),
                              ),
                            ),
                            if (wide) ...actions,
                          ],
                        ),
                        if (Publications.local)
                          const Text(
                            'Демо • Изменения хранятся в этом браузере',
                            style: TextStyle(color: muted, fontSize: 13),
                          ),
                        const SizedBox(height: 18),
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
