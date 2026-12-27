import 'dart:math' as math;
import 'package:flutter/material.dart';

/// The drawing occupies the right edge, leaving room for multi-line lesson titles.
class SubjectCover extends CustomPainter {
  const SubjectCover(this.subject);
  final String subject;

  @override
  void paint(Canvas canvas, Size size) {
    final palette = switch (subject) {
      'history' => [0xff053830, 0xff12534b, 0xffd9a767],
      'math' => [0xff102849, 0xff193f68, 0xff318da4],
      _ => [0xff063b40, 0xff0b6267, 0xff59aeaa],
    };
    final bounds = Offset.zero & size;
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = LinearGradient(
          colors: palette.map(Color.new).toList(),
          stops: const [0, .55, 1],
        ).createShader(bounds),
    );
    final scale = math.min(size.width / 340, size.height / 198);
    canvas.save();
    canvas.translate(
      size.width - 150 * scale,
      (size.height - 200 * scale) * (subject == 'history' ? 1 : .5),
    );
    canvas.scale(scale);
    final pen = Paint()..isAntiAlias = true;
    void fill(Path path, int color) {
      canvas.drawPath(
        path,
        pen
          ..style = PaintingStyle.fill
          ..shader = null
          ..color = Color(color),
      );
    }

    void stroke(Path path, int color, [double width = 1]) {
      canvas.drawPath(
        path,
        pen
          ..shader = null
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round
          ..strokeWidth = width
          ..color = Color(color),
      );
    }

    void line(
      double x,
      double y,
      double u,
      double v,
      int color, [
      double width = 1,
    ]) => stroke(
      Path()
        ..moveTo(x, y)
        ..lineTo(u, v),
      color,
      width,
    );
    void rect(double x, double y, double w, double h, int color) =>
        fill(Path()..addRect(Rect.fromLTWH(x, y, w, h)), color);
    void dot(double x, double y, double r, int color) => fill(
      Path()..addOval(Rect.fromCircle(center: Offset(x, y), radius: r)),
      color,
    );
    Path poly(List<double> a) {
      final p = Path()..moveTo(a[0], a[1]);
      for (int i = 2; i < a.length; i += 2) {
        p.lineTo(a[i], a[i + 1]);
      }
      return p..close();
    }

    void shade(Path path, List<int> colors, {bool vertical = false}) {
      canvas.drawPath(
        path,
        Paint()
          ..shader = LinearGradient(
            begin: vertical ? Alignment.topCenter : Alignment.centerLeft,
            end: vertical ? Alignment.bottomCenter : Alignment.centerRight,
            colors: colors.map(Color.new).toList(),
          ).createShader(path.getBounds()),
      );
    }

    void star(double x, double y, double r) {
      fill(
        poly([
          x,
          y - r,
          x + r * .23,
          y - r * .22,
          x + r * .7,
          y,
          x + r * .23,
          y + r * .22,
          x,
          y + r,
          x - r * .23,
          y + r * .22,
          x - r * .7,
          y,
          x - r * .23,
          y - r * .22,
        ]),
        0xffffe8a5,
      );
    }

    if (subject == 'history') {
      dot(99, 60, 48, 0x26ffe094);
      dot(99, 60, 40, 0x36ffdf93);
      dot(99, 60, 33, 0xffffd687);
      for (final (x, y) in [(29.0, 45.0), (47.0, 34.0), (39.0, 55.0)]) {
        stroke(
          Path()
            ..moveTo(x - 7, y - 2)
            ..quadraticBezierTo(x - 2, y - 2, x, y + 2)
            ..quadraticBezierTo(x + 3, y - 3, x + 8, y - 4),
          0xff133f3d,
          1.4,
        );
      }
      fill(
        poly([
          -45,
          157,
          16,
          106,
          29,
          113,
          62,
          85,
          114,
          116,
          150,
          83,
          150,
          200,
          -45,
          200,
        ]),
        0xff547971,
      );
      fill(
        poly([-42, 160, 23, 128, 67, 137, 147, 107, 169, 202, -42, 202]),
        0xff285850,
      );
      // Turquoise ribbed dome, patterned drum and brick entrance portal.
      rect(65, 91, 65, 44, 0xffaa683a);
      rect(70, 84, 56, 22, 0xff0d5961);
      for (double x = 71; x < 126; x += 5) {
        fill(poly([x, 93, x + 2.5, 87, x + 5, 93, x + 2.5, 99]), 0xff69d4c6);
      }
      final dome = Path()
        ..moveTo(66, 86)
        ..cubicTo(60, 65, 88, 59, 98, 46)
        ..cubicTo(109, 59, 136, 65, 130, 86)
        ..close();
      shade(dome, [0xff065467, 0xff088b98, 0xff60d8ca, 0xff178692, 0xff07485c]);
      for (double i = -1; i <= 1; i += .16) {
        stroke(
          Path()
            ..moveTo(98, 47)
            ..cubicTo(98 + 18 * i, 62, 98 + 34 * i, 64, 98 + 31 * i, 85),
          0x78003f58,
          1.2,
        );
      }
      line(98, 46, 98, 38, 0xff915225, 1.5);
      dot(98, 42, 2, 0xfff6bb53);
      rect(65, 84, 66, 3, 0xffebbf77);
      rect(68, 99, 61, 3, 0xffe9af62);
      rect(46, 103, 97, 65, 0xffbd7642);
      rect(50, 109, 89, 54, 0xff287883);
      for (double x = 51; x < 139; x += 8) {
        for (double y = 110; y < 161; y += 9) {
          stroke(
            poly([x, y + 4, x + 4, y, x + 8, y + 4, x + 4, y + 9]),
            0xff8ad3bd,
            1.1,
          );
        }
      }
      rect(136, 100, 9, 68, 0xffd79a5d);
      rect(30, 87, 74, 83, 0xff975632);
      rect(30, 87, 65, 83, 0xffe1a966);
      for (double y = 90; y < 168; y += 4) {
        line(30, y, 95, y, 0x45a26237, .7);
      }
      rect(29, 85, 67, 4, 0xffffda95);
      rect(95, 85, 10, 4, 0xffa26034);
      Path arch(double left, double right, double top) {
        final mid = (left + right) / 2;
        return Path()
          ..moveTo(left, 169)
          ..lineTo(left, top + 29)
          ..quadraticBezierTo(left, top + 11, mid, top)
          ..quadraticBezierTo(right, top + 11, right, top + 29)
          ..lineTo(right, 169)
          ..close();
      }

      fill(arch(37, 88, 94), 0xffac633b);
      fill(arch(40, 85, 98), 0xff704131);
      fill(arch(46, 84, 102), 0xff432e2c);
      fill(arch(51, 79, 120), 0xff137476);
      fill(arch(54, 76, 124), 0xff092e35);
      rect(58, 145, 14, 24, 0xffbb7541);
      line(65, 145, 65, 169, 0xff613822);
      rect(25, 168, 125, 4, 0xffeab971);
      rect(20, 172, 130, 4, 0xff96613d);
      fill(
        Path()
          ..moveTo(-70, 184)
          ..quadraticBezierTo(15, 158, 102, 180)
          ..lineTo(150, 166)
          ..lineTo(150, 210)
          ..lineTo(-70, 210)
          ..close(),
        0xff174b3c,
      );
      fill(
        Path()
          ..moveTo(-40, 209)
          ..quadraticBezierTo(45, 196, 150, 174)
          ..lineTo(150, 210)
          ..close(),
        0xff0c352e,
      );
      for (final x in [13.0, 20.0, 145.0]) {
        fill(
          Path()
            ..moveTo(x, 176)
            ..quadraticBezierTo(x - 11, 159, x, 132 + x % 11)
            ..quadraticBezierTo(x + 10, 163, x, 176),
          0xff0c4037,
        );
      }
    } else if (subject == 'math') {
      for (double i = -40; i < 225; i += 14) {
        line(i, 0, i, 210, 0x2475d6f4, .7);
        line(-20, i, 150, i, 0x2475d6f4, .7);
      }
      stroke(
        Path()
          ..moveTo(4, 117)
          ..cubicTo(58, 116, 95, 10, 150, 49),
        0xafa4e7ef,
        1.5,
      );
      dot(118, 43, 4, 0xffffd07c);
      final face = poly([42, 65, 84, 43, 126, 65, 84, 88]);
      shade(face, [0xff72dacc, 0xffb7fff0]);
      shade(poly([42, 65, 84, 88, 84, 136, 42, 113]), [0xff298bba, 0xff38babd]);
      shade(poly([84, 88, 126, 65, 126, 113, 84, 136]), [
        0xff155697,
        0xff0b3868,
      ]);
      stroke(face, 0xffd1ffff, 1.2);
      line(84, 88, 84, 136, 0xff87e7fa);
      for (double y = 48; y < 111; y += 6) {
        line(84, y, 84, y + 2, 0x88e3fffb);
      }
      canvas.save();
      canvas.translate(34, 163);
      canvas.rotate(-.18);
      final ruler = poly([0, 0, 0, -72, 95, 0])
        ..fillType = PathFillType.evenOdd
        ..addPath(poly([14, -13, 14, -44, 55, -13]), Offset.zero);
      canvas.save();
      canvas.translate(0, 4);
      fill(ruler, 0xffb7752d);
      canvas.restore();
      shade(ruler, [0xffffd578, 0xffffefb0, 0xfff1a341]);
      for (int i = 1; i < 21; i++) {
        line(i * 4, -1, i * 4, i % 5 == 0 ? -8 : -5, 0xff88622f, .9);
      }
      canvas.restore();
      const ink = 0xffcaf9ff;
      line(38, 36, 52, 36, ink, 2.4);
      line(42, 36, 40, 47, ink, 2.4);
      stroke(
        Path()
          ..moveTo(48, 36)
          ..lineTo(48, 44)
          ..quadraticBezierTo(48, 49, 52, 46),
        ink,
        2.4,
      );
      line(105, 166, 115, 177, ink, 2.4);
      line(115, 166, 105, 177, ink, 2.4);
      stroke(
        Path()
          ..moveTo(119, 162)
          ..cubicTo(120, 156, 131, 160, 119, 168)
          ..lineTo(126, 168),
        ink,
        1.7,
      );
      line(68, 176, 68, 186, ink, 2);
      line(63, 181, 73, 181, ink, 2);
      star(131, 130, 5);
      star(73, 23, 6);
    } else {
      dot(87, 95, 60, 0x1effd382);
      dot(87, 95, 48, 0x2affce79);
      star(51, 57, 7);
      star(32, 91, 5);
      star(119, 31, 6);
      star(134, 74, 4);
      fill(
        poly([13, 126, 77, 139, 137, 117, 149, 154, 80, 175, 5, 160]),
        0xff392738,
      );
      fill(
        poly([12, 121, 77, 136, 137, 113, 148, 150, 80, 170, 7, 156]),
        0xff197772,
      );
      for (int i = 6; i >= 0; i -= 2) {
        canvas.save();
        canvas.translate(0, i.toDouble());
        final l = Path()
          ..moveTo(78, 135)
          ..quadraticBezierTo(56, 112, 20, 113)
          ..lineTo(12, 146)
          ..quadraticBezierTo(54, 147, 79, 162)
          ..close();
        final r = Path()
          ..moveTo(78, 135)
          ..quadraticBezierTo(99, 108, 133, 107)
          ..lineTo(142, 141)
          ..quadraticBezierTo(107, 144, 79, 162)
          ..close();
        shade(l, [0xffffe7b1, 0xfffff4d6, 0xffdca968]);
        shade(r, [0xffedc288, 0xfffff7db, 0xffffdca1]);
        stroke(l, 0xffd89960, .8);
        stroke(r, 0xffd89960, .8);
        canvas.restore();
      }
      for (double dy = 0; dy < 21; dy += 5) {
        stroke(
          Path()
            ..moveTo(25, 121 + dy)
            ..quadraticBezierTo(50, 122 + dy, 70, 137 + dy),
          0x97a96a45,
          1,
        );
        stroke(
          Path()
            ..moveTo(89, 136 + dy)
            ..quadraticBezierTo(107, 120 + dy, 129, 116 + dy),
          0x97a96a45,
          1,
        );
      }
      fill(poly([45, 151, 55, 154, 48, 180, 44, 173, 36, 176]), 0xffdd663c);
      final feather = Path()
        ..moveTo(61, 111)
        ..cubicTo(51, 67, 94, 41, 135, 25)
        ..quadraticBezierTo(125, 50, 108, 65)
        ..lineTo(99, 71)
        ..lineTo(108, 69)
        ..quadraticBezierTo(90, 97, 61, 111);
      shade(feather, [0xff217d80, 0xff60d6bd, 0xfff6e399]);
      stroke(
        Path()
          ..moveTo(49, 133)
          ..quadraticBezierTo(79, 70, 130, 30),
        0xffffdf98,
        2,
      );
      star(91, 100, 6);
      star(21, 69, 3);
    }
    canvas.restore();
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = LinearGradient(
          colors: [
            Color(palette.first),
            Color(palette[1]),
            Color(palette[1]).withValues(alpha: .86),
            Color(palette[1]).withValues(alpha: 0),
          ],
          stops: const [0, .46, .58, .74],
        ).createShader(bounds),
    );
  }

  @override
  bool shouldRepaint(SubjectCover oldDelegate) =>
      oldDelegate.subject != subject;
}
