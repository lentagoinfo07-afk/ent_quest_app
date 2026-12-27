import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Removes raised edges in this subtree, including modal sheets.
class FlatControls extends InheritedTheme {
  const FlatControls({super.key, required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<FlatControls>() != null;

  @override
  Widget wrap(BuildContext context, Widget child) => FlatControls(child: child);

  @override
  bool updateShouldNotify(FlatControls oldWidget) => false;
}

@immutable
class QadamColors extends ThemeExtension<QadamColors> {
  const QadamColors({
    required this.canvas,
    required this.surface,
    required this.surfaceSoft,
    required this.border,
    required this.borderStrong,
    required this.ink,
    required this.inkMuted,
    required this.inkSubtle,
    required this.accent,
    required this.accentLip,
    required this.accentSoft,
    required this.accentInk,
    required this.history,
    required this.historyLip,
    required this.historySoft,
    required this.math,
    required this.mathLip,
    required this.mathSoft,
    required this.reading,
    required this.readingLip,
    required this.readingSoft,
    required this.danger,
    required this.dangerLip,
    required this.dangerSoft,
    required this.amber,
    required this.amberLip,
    required this.amberSoft,
  });

  final Color canvas;
  final Color surface;
  final Color surfaceSoft;
  final Color border;
  final Color borderStrong;
  final Color ink;
  final Color inkMuted;
  final Color inkSubtle;
  final Color accent;
  final Color accentLip;
  final Color accentSoft;
  final Color accentInk;
  final Color history;
  final Color historyLip;
  final Color historySoft;
  final Color math;
  final Color mathLip;
  final Color mathSoft;
  final Color reading;
  final Color readingLip;
  final Color readingSoft;
  final Color danger;
  final Color dangerLip;
  final Color dangerSoft;
  final Color amber;
  final Color amberLip;
  final Color amberSoft;

  Color subjectColor(String id) => switch (id) {
    'history' => history,
    'math' => math,
    _ => reading,
  };

  Color subjectLip(String id) => switch (id) {
    'history' => historyLip,
    'math' => mathLip,
    _ => readingLip,
  };

  Color subjectSoft(String id) => switch (id) {
    'history' => historySoft,
    'math' => mathSoft,
    _ => readingSoft,
  };

  static const light = QadamColors(
    canvas: Color(0xFFF3F6FA),
    surface: Color(0xFFFFFFFF),
    surfaceSoft: Color(0xFFEAF0F6),
    border: Color(0xFFDBE4EF),
    borderStrong: Color(0xFFBCCBDC),
    ink: Color(0xFF142741),
    inkMuted: Color(0xFF4D6077),
    inkSubtle: Color(0xFF78807B),
    accent: Color(0xFF007966),
    accentLip: Color(0xFF005648),
    accentSoft: Color(0xFFDCF7F0),
    accentInk: Color(0xFF06594E),
    history: Color(0xFFAE4925),
    historyLip: Color(0xFF99431F),
    historySoft: Color(0xFFFBEDE6),
    math: Color(0xFF235EC4),
    mathLip: Color(0xFF1A4796),
    mathSoft: Color(0xFFE8EFFB),
    reading: Color(0xFF0E7C7B),
    readingLip: Color(0xFF0A5D5C),
    readingSoft: Color(0xFFE5F4F4),
    danger: Color(0xFFC93B3B),
    dangerLip: Color(0xFF9B2B2B),
    dangerSoft: Color(0xFFFDECEC),
    amber: Color(0xFFD9820B),
    amberLip: Color(0xFFAA6507),
    amberSoft: Color(0xFFFEF4E3),
  );

  QadamColors get home => QadamColors(
    canvas: canvas,
    surface: surface,
    surfaceSoft: surfaceSoft,
    border: border,
    borderStrong: borderStrong,
    ink: ink,
    inkMuted: inkMuted,
    inkSubtle: inkSubtle,
    accent: const Color(0xFFC2592B),
    accentLip: historyLip,
    accentSoft: historySoft,
    accentInk: historyLip,
    history: history,
    historyLip: historyLip,
    historySoft: historySoft,
    math: math,
    mathLip: mathLip,
    mathSoft: mathSoft,
    reading: reading,
    readingLip: readingLip,
    readingSoft: readingSoft,
    danger: danger,
    dangerLip: dangerLip,
    dangerSoft: dangerSoft,
    amber: amber,
    amberLip: amberLip,
    amberSoft: amberSoft,
  );

  static const dark = QadamColors(
    canvas: Color(0xFF111312),
    surface: Color(0xFF191C1A),
    surfaceSoft: Color(0xFF232724),
    border: Color(0xFF2E3330),
    borderStrong: Color(0xFF404842),
    ink: Color(0xFFF2F4F2),
    inkMuted: Color(0xFF9FA8A2),
    inkSubtle: Color(0xFF79837C),
    accent: Color(0xFF3FB950),
    accentLip: Color(0xFF267B35),
    accentSoft: Color(0xFF172B1C),
    accentInk: Color(0xFF6EE27E),
    history: Color(0xFFE07A4C),
    historyLip: Color(0xFF9E4B25),
    historySoft: Color(0xFF2A1D17),
    math: Color(0xFF5A8FF0),
    mathLip: Color(0xFF2B54A8),
    mathSoft: Color(0xFF162133),
    reading: Color(0xFF38B2B0),
    readingLip: Color(0xFF1C7170),
    readingSoft: Color(0xFF142727),
    danger: Color(0xFFE55F5F),
    dangerLip: Color(0xFF9C3434),
    dangerSoft: Color(0xFF2B1818),
    amber: Color(0xFFF0A12D),
    amberLip: Color(0xFFA5690F),
    amberSoft: Color(0xFF2A2214),
  );

  @override
  ThemeExtension<QadamColors> copyWith() => this;

  @override
  ThemeExtension<QadamColors> lerp(
    covariant ThemeExtension<QadamColors>? other,
    double t,
  ) {
    if (other is! QadamColors) return this;
    return QadamColors(
      canvas: Color.lerp(canvas, other.canvas, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceSoft: Color.lerp(surfaceSoft, other.surfaceSoft, t)!,
      border: Color.lerp(border, other.border, t)!,
      borderStrong: Color.lerp(borderStrong, other.borderStrong, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      inkMuted: Color.lerp(inkMuted, other.inkMuted, t)!,
      inkSubtle: Color.lerp(inkSubtle, other.inkSubtle, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentLip: Color.lerp(accentLip, other.accentLip, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      accentInk: Color.lerp(accentInk, other.accentInk, t)!,
      history: Color.lerp(history, other.history, t)!,
      historyLip: Color.lerp(historyLip, other.historyLip, t)!,
      historySoft: Color.lerp(historySoft, other.historySoft, t)!,
      math: Color.lerp(math, other.math, t)!,
      mathLip: Color.lerp(mathLip, other.mathLip, t)!,
      mathSoft: Color.lerp(mathSoft, other.mathSoft, t)!,
      reading: Color.lerp(reading, other.reading, t)!,
      readingLip: Color.lerp(readingLip, other.readingLip, t)!,
      readingSoft: Color.lerp(readingSoft, other.readingSoft, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerLip: Color.lerp(dangerLip, other.dangerLip, t)!,
      dangerSoft: Color.lerp(dangerSoft, other.dangerSoft, t)!,
      amber: Color.lerp(amber, other.amber, t)!,
      amberLip: Color.lerp(amberLip, other.amberLip, t)!,
      amberSoft: Color.lerp(amberSoft, other.amberSoft, t)!,
    );
  }
}

extension QadamThemeContext on BuildContext {
  QadamColors get qc => Theme.of(this).extension<QadamColors>()!;
}

ThemeData buildQadamTheme(Brightness brightness) {
  final isDark = brightness == Brightness.dark;
  final palette = isDark ? QadamColors.dark : QadamColors.light;
  final baseText = isDark
      ? ThemeData.dark().textTheme
      : ThemeData.light().textTheme;

  return ThemeData(
    pageTransitionsTheme: kIsWeb
        ? PageTransitionsTheme(
            builders: {
              for (final platform in TargetPlatform.values)
                platform: const FadeForwardsPageTransitionsBuilder(),
            },
          )
        : null,
    useMaterial3: true,
    brightness: brightness,
    scaffoldBackgroundColor: palette.canvas,
    colorScheme: ColorScheme.fromSeed(
      seedColor: palette.accent,
      brightness: brightness,
      surface: palette.surface,
      error: palette.danger,
    ),
    textTheme: GoogleFonts.rubikTextTheme(
      baseText,
    ).apply(bodyColor: palette.ink, displayColor: palette.ink),
    dividerColor: palette.border,
    extensions: [palette],
  );
}

TextStyle monoStyle({
  required double size,
  FontWeight weight = FontWeight.w700,
  Color? color,
}) {
  return GoogleFonts.jetBrainsMono(
    fontSize: size,
    fontWeight: weight,
    color: color,
    fontFeatures: const [FontFeature.tabularFigures()],
  ).copyWith(fontFamilyFallback: [GoogleFonts.rubik().fontFamily!]);
}
