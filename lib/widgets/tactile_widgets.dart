import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../theme/qadam_theme.dart';
import 'hearth_fire.dart';
import '../data/i18n.dart';

/// Physical 3D bottom-lip button inspired by Duolingo / uiverse.io.
class TactileButton extends StatefulWidget {
  const TactileButton({
    super.key,
    required this.onPressed,
    required this.backgroundColor,
    required this.lipColor,
    required this.child,
    this.borderColor,
    this.height = 50,
    this.radius = 16,
    this.lipHeight = 4,
    this.padding = const EdgeInsets.symmetric(horizontal: 18),
  });

  final VoidCallback? onPressed;
  final Color backgroundColor;
  final Color lipColor;
  final Color? borderColor;
  final Widget child;
  final double height;
  final double radius;
  final double lipHeight;
  final EdgeInsetsGeometry padding;

  @override
  State<TactileButton> createState() => _TactileButtonState();
}

class _TactileButtonState extends State<TactileButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final disabled = widget.onPressed == null;
    final lipHeight = FlatControls.of(context) ? 0.0 : widget.lipHeight;
    final lip = disabled ? context.qc.border : widget.lipColor;
    final bg = disabled ? context.qc.surfaceSoft : widget.backgroundColor;
    final shift = _pressed && !disabled
        ? math.max(0.0, lipHeight - 1)
        : 0.0;
    final bottomPad = lipHeight - shift;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(widget.radius),
        onTap: widget.onPressed,
        onHighlightChanged: (pressed) => setState(() => _pressed = pressed),
        child: AnimatedScale(
          scale: _pressed && !MediaQuery.disableAnimationsOf(context)
              ? .985
              : 1,
          duration: const Duration(milliseconds: 140),
          curve: Curves.easeOutCubic,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 80),
            curve: Curves.easeOut,
            margin: EdgeInsets.only(top: shift),
            padding: EdgeInsets.only(bottom: bottomPad),
            decoration: BoxDecoration(
              color: lipHeight == 0 ? Colors.transparent : lip,
              borderRadius: BorderRadius.circular(widget.radius),
            ),
            child: Container(
              height: widget.height - lipHeight,
              padding: widget.padding,
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(widget.radius - 1),
                border: widget.borderColor == null
                    ? null
                    : Border.all(
                        color: disabled
                            ? context.qc.border
                            : widget.borderColor!,
                        width: lipHeight == 0 ? 1 : 1.5,
                      ),
              ),
              alignment: Alignment.center,
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}

/// Tactile circular 3D lesson node for the Variant A zigzag trail.
class TactileCircleNode extends StatefulWidget {
  const TactileCircleNode({
    super.key,
    required this.color,
    required this.lipColor,
    required this.icon,
    this.onTap,
    this.size = 56,
  });

  final Color color;
  final Color lipColor;
  final Widget icon;
  final VoidCallback? onTap;
  final double size;

  @override
  State<TactileCircleNode> createState() => _TactileCircleNodeState();
}

class _TactileCircleNodeState extends State<TactileCircleNode> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final disabled = widget.onTap == null;
    final flat = FlatControls.of(context);
    final shift = !flat && _pressed && !disabled ? 3.0 : 0.0;
    final lip = flat ? 0.0 : 5.0 - shift;

    return GestureDetector(
      onTapDown: disabled ? null : (_) => setState(() => _pressed = true),
      onTapUp: disabled
          ? null
          : (_) {
              setState(() => _pressed = false);
              widget.onTap?.call();
            },
      onTapCancel: disabled ? null : () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 80),
        margin: EdgeInsets.only(top: shift),
        padding: EdgeInsets.only(bottom: lip),
        width: widget.size,
        height: widget.size + 1,
        decoration: BoxDecoration(
          color: flat ? null : widget.lipColor,
          shape: BoxShape.circle,
        ),
        child: Container(
          decoration: BoxDecoration(
            color: widget.color,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: widget.icon,
        ),
      ),
    );
  }
}

/// Curved dashed cubic Bézier connector linking exact node centers.
class ZigzagSegmentPainter extends CustomPainter {
  const ZigzagSegmentPainter({
    required this.fromX,
    required this.toX,
    required this.color,
  });

  final double fromX;
  final double toX;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.72)
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..moveTo(fromX, 0)
      ..cubicTo(
        fromX,
        size.height * 0.5,
        toX,
        size.height * 0.5,
        toX,
        size.height,
      );

    const dash = 6.0;
    const gap = 6.0;
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final end = math.min(distance + dash, metric.length);
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant ZigzagSegmentPainter oldDelegate) =>
      oldDelegate.fromX != fromX ||
      oldDelegate.toX != toX ||
      oldDelegate.color != color;
}

/// Circular progress ring around the current lesson node.
class ProgressRingPainter extends CustomPainter {
  const ProgressRingPainter({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width / 2) - 3;

    final trackPaint = Paint()
      ..color = color.withValues(alpha: 0.22)
      ..strokeWidth = 5
      ..style = PaintingStyle.stroke;
    canvas.drawCircle(center, radius, trackPaint);

    final arcPaint = Paint()
      ..color = color
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress.clamp(0.0, 1.0),
      false,
      arcPaint,
    );
  }

  @override
  bool shouldRepaint(covariant ProgressRingPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}

/// Minimal header: Qadam logo mark, streak, XP, hearts ONLY (no language/sound).
class QadamTopBar extends StatelessWidget {
  const QadamTopBar({
    super.key,
    required this.lang,
    required this.streak,
    required this.xp,
    required this.hearts,
    this.trailing,
  });

  final Widget? trailing;
  final String lang;
  final int streak;
  final int xp;
  final int hearts;

  @override
  Widget build(BuildContext context) {
    final qc = context.qc;
    final flat = FlatControls.of(context);
    return Container(
      height: 58,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: qc.canvas,
        border: Border(bottom: BorderSide(color: qc.border, width: 1)),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: flat ? null : qc.accentLip,
              borderRadius: BorderRadius.circular(10),
            ),
            padding: EdgeInsets.only(bottom: flat ? 0 : 3),
            child: Container(
              decoration: BoxDecoration(
                color: qc.accent,
                borderRadius: BorderRadius.circular(9),
              ),
              alignment: Alignment.center,
              child: SvgPicture.string(
                '<svg viewBox="0 0 24 24" fill="none" stroke="white" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M5 17h4v-4h4V9h6"/></svg>',
                width: 18,
                height: 18,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            'Qadam',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: qc.ink,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: qc.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: qc.border),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _Stat(
                        label: AppCopy.tr(
                          lang,
                          kk: 'Қатарынан оқыған күндер',
                          ru: 'Дней подряд',
                          en: 'Day streak',
                        ),
                        value: streak,
                        icon: HearthFireIcon(active: streak > 0, size: 24),
                      ),
                      SizedBox(
                        height: 18,
                        child: VerticalDivider(
                          width: 20,
                          thickness: 1,
                          color: qc.border,
                        ),
                      ),
                      _Stat(
                        label: AppCopy.tr(
                          lang,
                          kk: 'Тәжірибе ұпайы',
                          ru: 'Очки опыта',
                          en: 'Experience points',
                        ),
                        value: xp,
                        icon: Icon(
                          Icons.bolt_rounded,
                          size: 24,
                          color: qc.accent,
                        ),
                      ),
                      SizedBox(
                        height: 18,
                        child: VerticalDivider(
                          width: 20,
                          thickness: 1,
                          color: qc.border,
                        ),
                      ),
                      _Stat(
                        label: AppCopy.tr(
                          lang,
                          kk: 'Қалған жүректер',
                          ru: 'Осталось жизней',
                          en: 'Hearts left',
                        ),
                        value: hearts,
                        icon: Icon(
                          Icons.favorite_rounded,
                          size: 21,
                          color: qc.danger,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, required this.icon});
  final String label;
  final int value;
  final Widget icon;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      value: '$value',
      excludeSemantics: true,
      child: Tooltip(
        message: '$label · $value',
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            icon,
            const SizedBox(width: 4),
            AnimatedSwitcher(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 220),
              transitionBuilder: (child, animation) => ScaleTransition(
                scale: CurvedAnimation(
                  parent: animation,
                  curve: Curves.easeOutBack,
                ),
                child: child,
              ),
              child: Text(
                '$value',
                key: ValueKey(value),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: context.qc.ink,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Custom flat SVG illustrations for the 3 mandatory subjects.
class SubjectHeroSvg extends StatelessWidget {
  const SubjectHeroSvg({super.key, required this.subjectId});
  final String subjectId;

  static const _historySvg = '''
<svg viewBox="0 0 116 96" xmlns="http://www.w3.org/2000/svg">
  <circle cx="84" cy="24" r="14" fill="#F6C86E"/>
  <path d="M0 64 Q30 46 62 60 T116 52 L116 96 L0 96 Z" fill="white" fill-opacity="0.16"/>
  <path d="M0 74 Q42 58 80 71 T116 66 L116 96 L0 96 Z" fill="#9A421D" fill-opacity="0.55"/>
  <g transform="translate(26, 36)">
    <path d="M6 34 C6 17 18 9 32 9 C46 9 58 17 58 34 Z" fill="#FBF5EC"/>
    <path d="M23 9 C26 4 38 4 41 9 Z" fill="#E8D8BE"/>
    <ellipse cx="32" cy="9" rx="9" ry="2.6" fill="#C2592B" fill-opacity="0.35"/>
    <rect x="6" y="34" width="52" height="16" rx="2" fill="#F3E8D6"/>
    <rect x="6" y="31" width="52" height="4.5" rx="2" fill="#D97B3A"/>
    <path d="M12 33.2 L16 33.2 M22 33.2 L26 33.2 M38 33.2 L42 33.2 M48 33.2 L52 33.2" stroke="#FBF5EC" stroke-width="1.6" stroke-linecap="round"/>
    <path d="M25 50 L25 39 C25 36.5 39 36.5 39 39 L39 50 Z" fill="#7C3416"/>
    <line x1="32" y1="37" x2="32" y2="50" stroke="#A64E27" stroke-width="1.2"/>
    <path d="M10 38 L22 49 M10 47 L20 38 M42 38 L54 49 M44 49 L54 38" stroke="#D5C2A3" stroke-width="1.1"/>
  </g>
</svg>
''';

  static const _mathSvg = '''
<svg viewBox="0 0 116 96" xmlns="http://www.w3.org/2000/svg">
  <rect x="10" y="12" width="96" height="72" rx="14" fill="white" fill-opacity="0.12"/>
  <circle cx="44" cy="44" r="21" fill="#F2F6FD"/>
  <path d="M44 44 L44 23 A21 21 0 0 1 63 53 Z" fill="#F6C86E"/>
  <path d="M54 74 L94 74 L94 34 Z" fill="#E3ECFB" fill-opacity="0.96"/>
  <path d="M74 66 L86 66 L86 54 Z" fill="#235EC4"/>
  <circle cx="24" cy="24" r="7" fill="#7AB3FF"/>
  <path d="M24 20.5 v7 M20.5 24 h7" stroke="#18438F" stroke-width="2" stroke-linecap="round"/>
</svg>
''';

  static const _readingSvg = '''
<svg viewBox="0 0 116 96" xmlns="http://www.w3.org/2000/svg">
  <circle cx="58" cy="26" r="18" fill="white" fill-opacity="0.16"/>
  <g transform="translate(14, 24)">
    <path d="M4 10 C18 4 32 6 44 13 L44 58 C32 51 18 49 4 55 Z" fill="#F4FAFA"/>
    <path d="M84 10 C70 4 56 6 44 13 L44 58 C56 51 70 49 84 55 Z" fill="#E3F2F2"/>
    <line x1="44" y1="13" x2="44" y2="58" stroke="#0A5D5C" stroke-width="2.2"/>
    <path d="M12 21 h22 M12 29 h24 M12 37 h19 M12 45 h21" stroke="#629F9E" stroke-width="2.4" stroke-linecap="round"/>
    <path d="M52 21 h24 M52 29 h20 M52 37 h24 M52 45 h16" stroke="#629F9E" stroke-width="2.4" stroke-linecap="round"/>
    <path d="M62 8 v19 l5 -4 l5 4 v-19 Z" fill="#F6C86E"/>
  </g>
</svg>
''';

  @override
  Widget build(BuildContext context) {
    final svg = switch (subjectId) {
      'history' => _historySvg,
      'math' => _mathSvg,
      _ => _readingSvg,
    };
    return Container(
      width: 92,
      height: 78,
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
      ),
      clipBehavior: Clip.antiAlias,
      child: SvgPicture.string(svg, fit: BoxFit.cover),
    );
  }
}

class StarsRow extends StatelessWidget {
  const StarsRow({super.key, required this.stars});
  final int stars;

  @override
  Widget build(BuildContext context) {
    final qc = context.qc;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (i) {
        final filled = i < stars;
        return Icon(
          Icons.star_rounded,
          size: 14,
          color: filled ? qc.amber : qc.borderStrong,
        );
      }),
    );
  }
}
