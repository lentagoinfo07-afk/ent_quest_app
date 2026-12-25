import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Kazakh hearth fire (`ошақ`) icon with unmistakably clear LIT vs EXTINGUISHED states.
/// - Lit (`active: true`): warm orange-gold animated flame, soft glow halo, rising spark.
/// - Extinguished (`active: false`): cool grey ash stones, dark charred logs, gentle grey smoke wisp.
class HearthFireIcon extends StatefulWidget {
  const HearthFireIcon({
    super.key,
    required this.active,
    this.size = 20,
    this.animate = true,
  });

  final bool active;
  final double size;
  final bool animate;

  @override
  State<HearthFireIcon> createState() => _HearthFireIconState();
}

class _HearthFireIconState extends State<HearthFireIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final disableAnim = MediaQuery.disableAnimationsOf(context) || !widget.animate;
    if (disableAnim) {
      return CustomPaint(
        size: Size.square(widget.size),
        painter: _HearthPainter(active: widget.active, t: 0.5),
      );
    }
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, _) => CustomPaint(
        size: Size.square(widget.size),
        painter: _HearthPainter(active: widget.active, t: _ctrl.value),
      ),
    );
  }
}

class _HearthPainter extends CustomPainter {
  const _HearthPainter({required this.active, required this.t});
  final bool active;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    if (active) {
      // Soft warm glow behind active flame
      canvas.drawCircle(
        Offset(w * 0.5, h * 0.5),
        w * (0.38 + 0.05 * t),
        Paint()..color = const Color(0xFFF6C86E).withValues(alpha: 0.28),
      );
    }

    // Crossed firewood logs (warm cedar when lit, charred dark ash when out)
    final woodPaint = Paint()
      ..color = active ? const Color(0xFF8C4A22) : const Color(0xFF4F4D49)
      ..strokeWidth = w * 0.1
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(w * 0.24, h * 0.78), Offset(w * 0.76, h * 0.7), woodPaint);
    canvas.drawLine(Offset(w * 0.24, h * 0.7), Offset(w * 0.76, h * 0.78), woodPaint);

    // Stone ring (ошақ)
    final stonePaint = Paint()
      ..color = active ? const Color(0xFF8F887E) : const Color(0xFF9E9D99);
    final stoneDark = Paint()
      ..color = active ? const Color(0xFF6B655D) : const Color(0xFF7B7A77);
    final stones = [
      Offset(w * 0.2, h * 0.8),
      Offset(w * 0.36, h * 0.86),
      Offset(w * 0.54, h * 0.87),
      Offset(w * 0.72, h * 0.84),
      Offset(w * 0.82, h * 0.78),
    ];
    for (var i = 0; i < stones.length; i++) {
      canvas.drawOval(
        Rect.fromCenter(center: stones[i], width: w * 0.22, height: h * 0.14),
        i.isEven ? stonePaint : stoneDark,
      );
    }

    if (!active) {
      // Extinguished state: cool ash mound + gentle drifting grey smoke wisp
      canvas.drawOval(
        Rect.fromCenter(center: Offset(w * 0.5, h * 0.72), width: w * 0.36, height: h * 0.13),
        Paint()..color = const Color(0xFFBDBCB8),
      );
      final drift = (t - 0.5) * w * 0.08;
      final smoke = Path()
        ..moveTo(w * 0.44, h * 0.62)
        ..cubicTo(w * 0.34 + drift, h * 0.48, w * 0.56 - drift, h * 0.34, w * 0.46 + drift, h * 0.18);
      canvas.drawPath(
        smoke,
        Paint()
          ..color = const Color(0xFF9EA29F).withValues(alpha: 0.7)
          ..strokeWidth = w * 0.07
          ..strokeCap = StrokeCap.round
          ..style = PaintingStyle.stroke,
      );
      final smoke2 = Path()
        ..moveTo(w * 0.58, h * 0.64)
        ..cubicTo(w * 0.66 - drift, h * 0.5, w * 0.52 + drift, h * 0.38, w * 0.6 - drift, h * 0.25);
      canvas.drawPath(
        smoke2,
        Paint()
          ..color = const Color(0xFFB5B8B5).withValues(alpha: 0.55)
          ..strokeWidth = w * 0.055
          ..strokeCap = StrokeCap.round
          ..style = PaintingStyle.stroke,
      );
      return;
    }

    // Lit state: vibrant outer flame + golden core + rising spark
    final tipY = h * (0.11 + (0.1 * (1 - t)));
    final sway = math.sin(t * math.pi * 3) * w * .075;
    final outer = Path()
      ..moveTo(w * 0.5, h * 0.74)
      ..cubicTo(w * 0.15, h * 0.64, w * 0.22, h * 0.35, w * 0.5 + sway, tipY)
      ..cubicTo(w * 0.78, h * 0.35, w * 0.85, h * 0.64, w * 0.5, h * 0.74)
      ..close();
    canvas.drawPath(outer, Paint()..color = const Color(0xFFE0641F));

    final inner = Path()
      ..moveTo(w * 0.5, h * 0.72)
      ..cubicTo(w * 0.31, h * 0.65, w * 0.35, h * 0.45, w * 0.5 + sway * 0.5, tipY + h * 0.2)
      ..cubicTo(w * 0.65, h * 0.45, w * 0.69, h * 0.65, w * 0.5, h * 0.72)
      ..close();
    canvas.drawPath(inner, Paint()..color = const Color(0xFFF9C846));

    // Tiny rising spark ember
    canvas.drawCircle(
      Offset(w * .5 + sway * .8, h * (0.24 - 0.12 * t)),
      w * 0.045,
      Paint()..color = const Color(0xFFF7C348).withValues(alpha: 0.9 - 0.4 * t),
    );
  }

  @override
  bool shouldRepaint(covariant _HearthPainter old) =>
      old.active != active || old.t != t;
}
