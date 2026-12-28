import 'package:flutter/material.dart';

class MotivationCard extends StatelessWidget {
  const MotivationCard({
    super.key,
    required this.text,
    required this.color,
    required this.lang,
  });
  final String text, lang;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final accent = Color.lerp(
      color,
      dark ? Colors.white : Colors.black,
      dark ? .5 : .21,
    )!;
    return Container(
      padding: const EdgeInsets.fromLTRB(13, 13, 16, 14),
      decoration: BoxDecoration(
        color: Color.alphaBlend(
          color.withValues(alpha: dark ? .13 : .075),
          dark ? const Color(0xff19222c) : Colors.white,
        ),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: color.withValues(alpha: .24)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withValues(alpha: .13),
            ),
            child: Icon(Icons.format_quote_rounded, size: 24, color: accent),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  switch (lang) {
                    'ru' => 'Мысль дня',
                    'en' => 'Thought of the day',
                    _ => 'Бүгінгі ой',
                  },
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: accent,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  text,
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.4,
                    fontWeight: FontWeight.w600,
                    color: dark ? Colors.white : const Color(0xff252723),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
