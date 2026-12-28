import 'studio_language.dart';
import 'package:flutter/material.dart';
import 'studio_shell.dart';

const soft = selectedTone;
const caption = TextStyle(fontSize: 13, color: muted);
const strong = TextStyle(fontSize: 15, color: ink, fontWeight: FontWeight.w600);
IconData subjectIcon(String id) => switch (id) {
  'history' => Icons.account_balance_rounded,
  'math' => Icons.calculate_outlined,
  _ => Icons.auto_stories_outlined,
};

class BadgeIcon extends StatelessWidget {
  const BadgeIcon(this.icon, {super.key, this.color = pine, this.bg = soft});
  final IconData icon;
  final Color color, bg;
  @override
  Widget build(BuildContext context) => Container(
    width: 39,
    height: 39,
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Icon(icon, color: color, size: 21),
  );
}

class Finder extends StatefulWidget {
  const Finder(this.hint, this.change, {super.key});
  final String hint;
  final ValueChanged<String> change;
  @override
  State<Finder> createState() => _FinderState();
}

class _FinderState extends State<Finder> {
  final input = TextEditingController();
  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TextField(
    controller: input,
    style: strong.copyWith(fontWeight: FontWeight.normal),
    decoration: InputDecoration(
      hintText: widget.hint,
      hintStyle: caption,
      prefixIcon: const Icon(Icons.search_rounded, color: muted, size: 21),
      suffixIcon: input.text.isEmpty
          ? null
          : IconButton(
              tooltip: context.tr('Очистить поиск', 'Іздеуді тазарту'),
              icon: const Icon(Icons.close, size: 18),
              onPressed: () {
                input.clear();
                widget.change('');
                setState(() {});
              },
            ),
    ),
    onChanged: (s) {
      widget.change(s.trim().toLowerCase());
      setState(() {});
    },
  );
}

class EmptyPanel extends StatelessWidget {
  const EmptyPanel(this.icon, this.title, this.text, {super.key, this.action});
  final IconData icon;
  final String title, text;
  final Widget? action;
  @override
  Widget build(BuildContext context) => StudioPanel(
    children: [
      const SizedBox(height: 26),
      Center(child: BadgeIcon(icon)),
      const SizedBox(height: 14),
      Text(title, style: heading, textAlign: TextAlign.center),
      const SizedBox(height: 6),
      Text(text, style: caption, textAlign: TextAlign.center),
      if (action != null)
        Padding(
          padding: const EdgeInsets.only(top: 16),
          child: Center(child: action),
        ),
      const SizedBox(height: 26),
    ],
  );
}

class Strip extends StatelessWidget {
  const Strip(this.items, this.selected, this.choose, {super.key});
  final List<(String, IconData, int)> items;
  final int selected;
  final ValueChanged<int> choose;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, b) {
      final mini = b.maxWidth < 600;
      return Row(
        children: [
          for (final (i, e) in items.indexed) ...[
            if (i > 0) SizedBox(width: mini ? 6 : 12),
            Expanded(
              child: Material(
                color: i == selected ? pine : panel,
                shape: RoundedRectangleBorder(
                  side: BorderSide(color: i == selected ? pine : line),
                  borderRadius: BorderRadius.circular(16),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => choose(i),
                  child: Padding(
                    padding: EdgeInsets.all(mini ? 9 : 16),
                    child: Flex(
                      direction: mini ? Axis.vertical : Axis.horizontal,
                      children: [
                        if (!mini) ...[
                          BadgeIcon(
                            e.$2,
                            color: i == selected ? panel : pine,
                            bg: i == selected ? Colors.white12 : soft,
                          ),
                          const SizedBox(width: 10),
                        ],
                        Flexible(
                          fit: FlexFit.loose,
                          flex: mini ? 0 : 1,
                          child: Align(
                            alignment: mini
                                ? Alignment.center
                                : Alignment.centerLeft,
                            child: FittedBox(
                              child: Text(
                                e.$1,
                                style: strong.copyWith(
                                  fontSize: mini ? 13 : 15,
                                  color: i == selected ? Colors.white : ink,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Text(
                          '${e.$3}',
                          style: TextStyle(
                            fontSize: mini ? 16 : 20,
                            fontWeight: FontWeight.bold,
                            color: i == selected ? panel : pine,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      );
    },
  );
}
