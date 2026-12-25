import 'package:flutter/material.dart';

/// Distant peaks and steppe, drawn to fill the illustration side of the banner.
class SteppeLandscape extends StatelessWidget {
  const SteppeLandscape({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final night = Theme.of(context).brightness == Brightness.dark;
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: CustomPaint(painter: _SteppePainter(night), child: child),
    );
  }
}

class _SteppePainter extends CustomPainter {
  const _SteppePainter(this.night);
  final bool night;
  @override
  void paint(Canvas canvas, Size size) {
    final brush = Paint();
    void fill(Path path, int day, int evening) {
      brush.color = Color(night ? evening : day);
      canvas.drawPath(path, brush);
    }

    canvas.drawRect(
      Offset.zero & size,
      brush..color = Color(night ? 0xff1b3834 : 0xffdff1e7),
    );
    canvas.save();
    canvas.scale(size.width / 368, size.height / 176);
    // The sun/moon stays circular when the label wraps.
    canvas.save();
    canvas.translate(312, 46);
    canvas.scale(1, (size.width / 368) / (size.height / 176));
    canvas.drawCircle(
      Offset.zero,
      28,
      brush..color = Color(night ? 0xffffd299 : 0xffffc472),
    );
    if (night) {
      canvas.drawCircle(
        const Offset(-10, -10),
        24,
        brush..color = const Color(0xff1b3834),
      );
    }
    canvas.restore();
    for (final (x, y, r) in const [
      (219.0, 26.0, 3.0),
      (266.0, 14.0, 2.5),
      (346.0, 58.0, 3.0),
      (214.0, 51.0, 2.0),
      (347.0, 19.0, 1.6),
    ]) {
      fill(
        Path()
          ..moveTo(x, y - r * 1.5)
          ..lineTo(x + r * .33, y - r * .3)
          ..lineTo(x + r, y)
          ..lineTo(x + r * .33, y + r * .3)
          ..lineTo(x, y + r * 1.5)
          ..lineTo(x - r * .33, y + r * .3)
          ..lineTo(x - r, y)
          ..lineTo(x - r * .33, y - r * .3)
          ..close(),
        0xff77ae99,
        0xffffe3b8,
      );
    }
    fill(
      Path()
        ..moveTo(141, 130)
        ..lineTo(208, 79)
        ..lineTo(216, 80)
        ..lineTo(245, 44)
        ..lineTo(260, 61)
        ..lineTo(267, 59)
        ..lineTo(301, 92)
        ..lineTo(335, 73)
        ..lineTo(351, 80)
        ..lineTo(368, 66)
        ..lineTo(368, 176)
        ..lineTo(141, 176)
        ..close(),
      0xffb2d9cc,
      0xff325953,
    );
    fill(
      Path()
        ..moveTo(224, 70)
        ..lineTo(245, 44)
        ..lineTo(260, 61)
        ..lineTo(267, 59)
        ..lineTo(283, 75)
        ..lineTo(266, 67)
        ..lineTo(259, 69)
        ..lineTo(249, 61)
        ..lineTo(250, 70)
        ..lineTo(241, 59)
        ..lineTo(236, 68)
        ..lineTo(234, 64)
        ..close(),
      0xfff9fffb,
      0xff87ada0,
    );
    fill(
      Path()
        ..moveTo(105, 163)
        ..lineTo(166, 120)
        ..lineTo(177, 125)
        ..lineTo(213, 87)
        ..lineTo(244, 111)
        ..lineTo(261, 104)
        ..lineTo(302, 118)
        ..lineTo(355, 89)
        ..lineTo(368, 95)
        ..lineTo(368, 176)
        ..lineTo(105, 176)
        ..close(),
      0xff87bcab,
      0xff2d6b5a,
    );
    fill(
      Path()
        ..moveTo(0, 165)
        ..cubicTo(105, 186, 159, 134, 237, 131)
        ..cubicTo(300, 128, 344, 113, 368, 101)
        ..lineTo(368, 176)
        ..lineTo(0, 176)
        ..close(),
      0xff68a68e,
      0xff245043,
    );
    fill(
      Path()
        ..moveTo(56, 176)
        ..cubicTo(163, 147, 285, 163, 368, 122)
        ..lineTo(368, 176)
        ..close(),
      0xff417d69,
      0xff123e34,
    );
    for (final (x, y, h) in const [
      (197.0, 155.0, 25.0),
      (210.0, 153.0, 39.0),
      (220.0, 155.0, 26.0),
      (352.0, 146.0, 37.0),
      (364.0, 151.0, 55.0),
    ]) {
      final tree = Path();
      for (var i = 0; i < 3; i++) {
        final dx = h * (.13 + i * .04);
        final top = y - h + i * h * .24;
        tree
          ..moveTo(x, top)
          ..lineTo(x - dx, top + h * .47)
          ..lineTo(x + dx, top + h * .47)
          ..close();
      }
      fill(tree, 0xff417d69, 0xff123e34);
    }
    fill(
      Path()
        ..moveTo(158, 176)
        ..cubicTo(221, 157, 290, 170, 368, 149)
        ..lineTo(368, 176)
        ..close(),
      0xff295f52,
      0xff102e29,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SteppePainter oldDelegate) => night != oldDelegate.night;
}
