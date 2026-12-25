import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Authentic 4-stage progressive Kazakh yurt (`киіз үй`) painter:
/// Unbuilt parts render as SOFT TRANSLUCENT SILHOUETTES (no dashed wireframes).
/// 1. кереге (wooden lattice walls & door frame)
/// 2. уыки (curved cedar dome poles)
/// 3. киіз (cream felt dome cover & terracotta басқұр band)
/// 4. шаңырақ (golden crown skylight ring & sunlit glow)
class YurtWidget extends StatelessWidget {
  const YurtWidget({
    super.key,
    required this.unlockedParts,
    this.highlightedPart,
    this.highlightProgress = 1.0,
    this.hearthActive = false,
    this.width = 180,
    this.height = 148,
  });

  final int unlockedParts;
  final int? highlightedPart;
  final double highlightProgress;
  final bool hearthActive;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(width, height),
      painter: _YurtPainter(
        unlockedParts: unlockedParts.clamp(0, 4),
        highlightedPart: highlightedPart,
        highlightProgress: highlightProgress.clamp(0.0, 1.0),
        hearthActive: hearthActive,
      ),
    );
  }
}

class _YurtPainter extends CustomPainter {
  const _YurtPainter({
    required this.unlockedParts,
    required this.highlightedPart,
    required this.highlightProgress,
    required this.hearthActive,
  });

  final int unlockedParts;
  final int? highlightedPart;
  final double highlightProgress;
  final bool hearthActive;

  double _dropY(int part, double travel) {
    if (highlightedPart != part) return 0;
    return (1 - highlightProgress) * -travel;
  }

  double _opacity(int part) {
    if (highlightedPart != part) return 1.0;
    return (0.15 + 0.85 * highlightProgress).clamp(0.0, 1.0);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final left = w * 0.12;
    final right = w * 0.88;
    final wallTop = h * 0.51;
    final wallBottom = h * 0.88;
    final domePeak = h * 0.14;
    final cx = w * 0.5;
    final doorW = w * 0.19;
    final doorLeft = cx - doorW / 2;
    final doorRight = cx + doorW / 2;

    // Ground ellipse shadow
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, wallBottom + h * 0.02),
        width: w * 0.86,
        height: h * 0.09,
      ),
      Paint()..color = const Color(0xFF5D5342).withValues(alpha: 0.16),
    );

    // Translucent silhouettes for ALL unbuilt parts (instead of dashed outlines!)
    final ghostFill = Paint()..color = const Color(0xFF6B5F4D).withValues(alpha: 0.14);
    final ghostBand = Paint()..color = const Color(0xFF6B5F4D).withValues(alpha: 0.1);
    final ghostEdge = Paint()
      ..color = const Color(0xFF6B5F4D).withValues(alpha: 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;

    if (unlockedParts < 1) {
      final wallRect = Rect.fromLTRB(left, wallTop, right, wallBottom);
      canvas.drawRect(wallRect, ghostFill);
      canvas.drawRect(wallRect, ghostEdge);
      // Ghost door notch
      canvas.drawRect(
        Rect.fromLTRB(doorLeft, wallTop + 4, doorRight, wallBottom),
        Paint()..color = const Color(0xFF6B5F4D).withValues(alpha: 0.12),
      );
    }

    if (unlockedParts < 3) {
      final domeSilhouette = Path()
        ..moveTo(left - 2, wallTop + 1)
        ..cubicTo(left - 2, h * 0.24, cx - w * 0.15, domePeak + h * 0.03, cx - w * 0.13, domePeak + h * 0.03)
        ..lineTo(cx + w * 0.13, domePeak + h * 0.03)
        ..cubicTo(cx + w * 0.15, domePeak + h * 0.03, right + 2, h * 0.24, right + 2, wallTop + 1)
        ..close();
      canvas.drawPath(domeSilhouette, unlockedParts >= 2 ? ghostBand : ghostFill);
      if (unlockedParts < 2) {
        canvas.drawPath(domeSilhouette, ghostEdge);
      }
    }

    if (unlockedParts < 4) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(cx, domePeak + h * 0.025), width: w * 0.26, height: h * 0.075),
        Paint()..color = const Color(0xFF6B5F4D).withValues(alpha: 0.18),
      );
    }

    // PART 1 — КЕРЕГЕ (wooden lattice wall + door frame)
    if (unlockedParts >= 1) {
      final dy = _dropY(1, h * 0.16);
      final alpha = _opacity(1);
      canvas.save();
      canvas.translate(0, dy);

      final isFresh = highlightedPart == 1;
      if (isFresh) {
        canvas.drawRect(
          Rect.fromLTRB(left - 4, wallTop - 4, right + 4, wallBottom + 2),
          Paint()..color = const Color(0xFFF6C86E).withValues(alpha: 0.24 * alpha),
        );
      }

      final backTint = Paint()
        ..color = const Color(0xFFF4ECDD).withValues(alpha: alpha * 0.9);
      canvas.drawRect(Rect.fromLTRB(left, wallTop, right, wallBottom), backTint);

      final woodLine = Paint()
        ..color = const Color(0xFF9E5E30).withValues(alpha: alpha)
        ..strokeWidth = math.max(1.8, w * 0.015)
        ..strokeCap = StrokeCap.round;

      const cols = 10;
      for (var i = 0; i < cols; i++) {
        final x = left + (right - left) * (i / cols);
        final nextX = left + (right - left) * ((i + 1) / cols);
        canvas.drawLine(Offset(x, wallTop), Offset(nextX, wallBottom), woodLine);
        canvas.drawLine(Offset(x, wallBottom), Offset(nextX, wallTop), woodLine);
      }

      final railPaint = Paint()
        ..color = const Color(0xFF7D4520).withValues(alpha: alpha)
        ..strokeWidth = math.max(3, w * 0.022)
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(Offset(left, wallTop), Offset(right, wallTop), railPaint);
      canvas.drawLine(Offset(left, wallBottom), Offset(right, wallBottom), railPaint);

      // Doorway + warm hearth glow when active
      canvas.drawRect(
        Rect.fromLTRB(doorLeft, wallTop + 2, doorRight, wallBottom),
        Paint()
          ..color = (hearthActive ? const Color(0xFF6B2D14) : const Color(0xFF4F3725))
              .withValues(alpha: alpha),
      );
      if (hearthActive) {
        canvas.drawCircle(
          Offset(cx, wallBottom - (wallBottom - wallTop) * 0.26),
          doorW * 0.34,
          Paint()..color = const Color(0xFFF9C846).withValues(alpha: alpha * 0.85),
        );
        canvas.drawCircle(
          Offset(cx, wallBottom - (wallBottom - wallTop) * 0.21),
          doorW * 0.2,
          Paint()..color = const Color(0xFFE0641F).withValues(alpha: alpha),
        );
      }
      canvas.drawRect(
        Rect.fromLTRB(doorLeft, wallTop + 1, doorRight, wallBottom),
        Paint()
          ..color = const Color(0xFFA86434).withValues(alpha: alpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(2.6, w * 0.02),
      );

      canvas.restore();
    }

    // PART 2 — УЫКИ (curved cedar dome poles)
    if (unlockedParts >= 2) {
      final dy = _dropY(2, h * 0.18);
      final alpha = _opacity(2);
      final isFresh = highlightedPart == 2;
      canvas.save();
      canvas.translate(0, dy);

      final polePaint = Paint()
        ..color = (isFresh ? const Color(0xFFE09128) : const Color(0xFFB56E35)).withValues(alpha: alpha)
        ..strokeWidth = math.max(2.6, w * 0.019)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;

      if (isFresh) {
        final glow = Paint()
          ..color = const Color(0xFFF6C86E).withValues(alpha: 0.42 * alpha)
          ..strokeWidth = math.max(7, w * 0.048)
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round;
        for (var i = 0; i <= 8; i++) {
          final t = i / 8;
          final bx = left + (right - left) * t;
          final tx = cx - w * 0.13 + (w * 0.26) * t;
          final p = Path()
            ..moveTo(bx, wallTop)
            ..quadraticBezierTo(bx * 0.72 + cx * 0.28, h * 0.24, tx, domePeak + h * 0.04);
          canvas.drawPath(p, glow);
        }
      }

      for (var i = 0; i <= 8; i++) {
        final t = i / 8;
        final bx = left + (right - left) * t;
        final tx = cx - w * 0.13 + (w * 0.26) * t;
        final p = Path()
          ..moveTo(bx, wallTop)
          ..quadraticBezierTo(bx * 0.72 + cx * 0.28, h * 0.24, tx, domePeak + h * 0.04);
        canvas.drawPath(p, polePaint);
      }

      canvas.restore();
    }

    // PART 3 — КИІЗ (felt dome cover + terracotta басқұр band)
    if (unlockedParts >= 3) {
      final dy = _dropY(3, h * 0.15);
      final alpha = _opacity(3);
      canvas.save();
      canvas.translate(0, dy);

      final domePath = Path()
        ..moveTo(left - 2, wallTop + 1)
        ..cubicTo(left - 2, h * 0.24, cx - w * 0.14, domePeak + h * 0.03, cx - w * 0.13, domePeak + h * 0.03)
        ..lineTo(cx + w * 0.13, domePeak + h * 0.03)
        ..cubicTo(cx + w * 0.14, domePeak + h * 0.03, right + 2, h * 0.24, right + 2, wallTop + 1)
        ..close();
      canvas.drawPath(domePath, Paint()..color = const Color(0xFFFBF5EA).withValues(alpha: alpha));
      canvas.drawPath(
        domePath,
        Paint()
          ..color = const Color(0xFFD1BF9F).withValues(alpha: alpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );

      final bandRect = RRect.fromRectAndRadius(
        Rect.fromLTRB(left - 3, wallTop - h * 0.048, right + 3, wallTop + h * 0.024),
        const Radius.circular(4),
      );
      canvas.drawRRect(bandRect, Paint()..color = const Color(0xFFC2592B).withValues(alpha: alpha));

      final tickPaint = Paint()
        ..color = const Color(0xFFFBF5EA).withValues(alpha: alpha)
        ..strokeWidth = math.max(1.8, w * 0.012)
        ..strokeCap = StrokeCap.round;
      for (var x = left + w * 0.05; x < right - w * 0.05; x += w * 0.08) {
        canvas.drawLine(
          Offset(x, wallTop - h * 0.012),
          Offset(x + w * 0.035, wallTop - h * 0.012),
          tickPaint,
        );
      }

      canvas.restore();
    }

    // PART 4 — ШАҢЫРАҚ (golden skylight crown ring)
    if (unlockedParts >= 4) {
      final dy = _dropY(4, h * 0.22);
      final alpha = _opacity(4);
      canvas.save();
      canvas.translate(0, dy);

      final crownCenter = Offset(cx, domePeak + h * 0.02);
      canvas.drawCircle(
        crownCenter,
        w * 0.16,
        Paint()..color = const Color(0xFFF7C348).withValues(alpha: 0.28 * alpha),
      );

      final ringRect = Rect.fromCenter(center: crownCenter, width: w * 0.28, height: h * 0.085);
      canvas.drawOval(ringRect, Paint()..color = const Color(0xFFE39C45).withValues(alpha: alpha));
      canvas.drawOval(
        ringRect,
        Paint()
          ..color = const Color(0xFF9C5418).withValues(alpha: alpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4,
      );

      final bar = Paint()
        ..color = const Color(0xFFFBF5EA).withValues(alpha: alpha)
        ..strokeWidth = math.max(2, w * 0.014)
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(
        Offset(cx - w * 0.09, crownCenter.dy - h * 0.01),
        Offset(cx + w * 0.09, crownCenter.dy + h * 0.01),
        bar,
      );
      canvas.drawLine(
        Offset(cx - w * 0.09, crownCenter.dy + h * 0.01),
        Offset(cx + w * 0.09, crownCenter.dy - h * 0.01),
        bar,
      );
      canvas.drawLine(
        Offset(cx, crownCenter.dy - h * 0.032),
        Offset(cx, crownCenter.dy + h * 0.032),
        bar,
      );

      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _YurtPainter old) =>
      old.unlockedParts != unlockedParts ||
      old.highlightedPart != highlightedPart ||
      old.highlightProgress != highlightProgress ||
      old.hearthActive != hearthActive;
}
