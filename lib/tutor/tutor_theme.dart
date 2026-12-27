import 'package:flutter/material.dart';
import '../theme/qadam_theme.dart';

/// Keep the tutor palette local to the chat, including its topic and history sheets.
class TutorTheme extends StatelessWidget {
  const TutorTheme({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final base = Theme.of(context);
    final dark = base.brightness == Brightness.dark;
    final colors = _palette(context.qc, dark);
    final theme = base.copyWith(
      scaffoldBackgroundColor: colors.canvas,
      dividerColor: colors.border,
      colorScheme: ColorScheme.fromSeed(
        seedColor: colors.accent,
        brightness: base.brightness,
        primary: colors.accentInk,
        onPrimary: dark ? colors.canvas : colors.surface,
        surface: colors.surface,
        onSurface: colors.ink,
        outlineVariant: colors.border,
        error: colors.danger,
      ),
      textTheme: base.textTheme.apply(
        bodyColor: colors.ink,
        displayColor: colors.ink,
      ),
      extensions: [
        ...base.extensions.values.where((e) => e is! QadamColors),
        colors,
      ],
    );
    return Theme(
      data: theme,
      child: Material(color: colors.canvas, child: child),
    );
  }

  QadamColors _palette(QadamColors base, bool dark) => QadamColors(
    canvas: Color(dark ? 0xFF101716 : 0xFFF3F6FA),
    surface: Color(dark ? 0xFF17201F : 0xFFFFFFFF),
    surfaceSoft: Color(dark ? 0xFF202E2B : 0xFFE6EDF2),
    border: Color(dark ? 0xFF2A3936 : 0xFFDEE3DA),
    borderStrong: Color(dark ? 0xFF455B55 : 0xFFBBC9BD),
    ink: Color(dark ? 0xFFF2F6F3 : 0xFF192D29),
    inkMuted: Color(dark ? 0xFFADBFBA : 0xFF526661),
    inkSubtle: Color(dark ? 0xFF8DA39D : 0xFF657772),
    accent: Color(dark ? 0xFF138065 : 0xFF107458),
    accentLip: Color(dark ? 0xFF0D574A : 0xFF0E5745),
    accentSoft: Color(dark ? 0xFF183A32 : 0xFFE0F1E9),
    accentInk: Color(dark ? 0xFF77E3BA : 0xFF09654F),
    history: Color(dark ? 0xFFFA9966 : 0xFFB74C23),
    historyLip: base.historyLip,
    historySoft: base.historySoft,
    math: dark ? const Color(0xFF84AEFB) : base.math,
    mathLip: base.mathLip,
    mathSoft: base.mathSoft,
    reading: dark ? const Color(0xFF63CDC4) : base.reading,
    readingLip: base.readingLip,
    readingSoft: base.readingSoft,
    danger: base.danger,
    dangerLip: base.dangerLip,
    dangerSoft: base.dangerSoft,
    amber: base.amber,
    amberLip: base.amberLip,
    amberSoft: base.amberSoft,
  );
}
