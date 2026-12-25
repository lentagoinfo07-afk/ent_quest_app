import 'package:flutter/material.dart';
import 'hearth_fire.dart';

class YurtInterior extends StatelessWidget {
  const YurtInterior({
    super.key,
    required this.active,
    required this.labels,
    required this.onSelect,
    required this.lit,
  });
  final int active;
  final List<String> labels;
  final ValueChanged<int> onSelect;
  final bool lit;
  static const spots = [
    Offset(180, 166),
    Offset(64, 127),
    Offset(300, 104),
    Offset(180, 218),
    Offset(117, 108),
    Offset(248, 153),
    Offset(43, 189),
    Offset(184, 60),
  ];
  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 1.5,
    child: LayoutBuilder(
      builder: (context, box) {
        final scale = box.maxWidth / 360;
        return Stack(
          children: [
            const Positioned.fill(child: CustomPaint(painter: _Interior())),
            Positioned(
              left: 155 * scale,
              top: 137 * scale,
              child: IgnorePointer(
                child: HearthFireIcon(active: lit, size: 50 * scale),
              ),
            ),
            for (final (i, spot) in spots.indexed)
              Positioned(
                left: spot.dx * scale - 23,
                top: spot.dy * scale - 23,
                child: Semantics(
                  button: true,
                  label: labels[i],
                  selected: i == active,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onSelect(i),
                    child: AnimatedContainer(
                      duration: MediaQuery.disableAnimationsOf(context)
                          ? Duration.zero
                          : const Duration(milliseconds: 230),
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: active == i
                              ? Colors.white
                              : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      alignment: Alignment.topRight,
                      child: Container(
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(
                          color: active == i
                              ? const Color(0xff169745)
                              : const Color(0xffffac37),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                          boxShadow: const [
                            BoxShadow(color: Colors.black26, blurRadius: 3),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    ),
  );
}

class _Interior extends CustomPainter {
  const _Interior();
  @override
  void paint(Canvas c, Size size) {
    c.scale(size.width / 360, size.height / 240);
    const wood = Color(0xff67372b),
        gold = Color(0xffffce72),
        red = Color(0xffaf392b),
        teal = Color(0xff126563),
        cream = Color(0xffffe6b2);
    void box(
      double x,
      double y,
      double w,
      double h,
      Color color, [
      double r = 3,
    ]) => c.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r)),
      Paint()..color = color,
    );
    void line(
      double x,
      double y,
      double u,
      double v,
      Color color,
      double width,
    ) => c.drawLine(
      Offset(x, y),
      Offset(u, v),
      Paint()
        ..color = color
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round,
    );
    void oval(double x, double y, double w, double h, Color color) =>
        c.drawOval(
          Rect.fromCenter(center: Offset(x, y), width: w, height: h),
          Paint()..color = color,
        );
    void diamond(double x, double y, double r, Color color) {
      c.drawPath(
        Path()
          ..moveTo(x - r, y)
          ..lineTo(x, y - r)
          ..lineTo(x + r, y)
          ..lineTo(x, y + r)
          ..close(),
        Paint()..color = color,
      );
    }

    box(0, 0, 360, 240, const Color(0xffefb774), 0);
    for (double x = -60; x < 440; x += 21) {
      line(180 + (x - 180) * .19, 0, x, 72, wood, 4);
      line(x, 72, x + 72, 145, const Color(0xffb66b40), 3);
      line(x, 72, x - 72, 145, const Color(0xffb66b40), 3);
    }
    oval(180, 0, 158, 40, wood);
    oval(180, 0, 138, 29, const Color(0xffb7e4e7));
    for (double x = 140; x <= 220; x += 20) {
      line(x, 0, x, 12, wood, 3);
    }
    box(0, 61, 360, 21, red, 0);
    for (double x = 0; x <= 360; x += 20) {
      diamond(x, 71, 9, cream);
      diamond(x, 71, 5, teal);
    }
    box(0, 143, 360, 100, const Color(0xffae6036), 0);
    box(0, 140, 360, 6, wood);
    // Woven wall hanging
    box(137, 43, 91, 92, wood);
    box(139, 44, 87, 88, red);
    box(144, 49, 77, 78, gold);
    box(147, 52, 71, 72, teal);
    diamond(182, 88, 34, cream);
    diamond(182, 88, 27, red);
    diamond(182, 88, 17, gold);
    diamond(182, 88, 9, teal);
    for (double x = 142; x < 226; x += 6) {
      line(x, 131, x, 138, gold, 2);
    }
    // Floor felt
    oval(180, 200, 408, 122, wood);
    oval(180, 200, 400, 115, red);
    oval(180, 200, 375, 103, gold);
    oval(180, 200, 365, 96, teal);
    c.save();
    c.translate(180, 205);
    c.scale(1, .52);
    for (double x = -130; x <= 130; x += 65) {
      diamond(x, 0, 32, cream);
      diamond(x, 0, 25, red);
      diamond(x, 0, 14, gold);
    }
    c.restore();
    // Chest with brass fittings
    box(14, 106, 89, 51, wood, 6);
    box(18, 111, 81, 41, teal);
    box(14, 116, 89, 5, gold);
    for (final x in [24.0, 88.0]) {
      box(x, 109, 5, 44, gold);
    }
    for (final x in [40.0, 77.0]) {
      diamond(x, 136, 9, gold);
      diamond(x, 136, 5, red);
    }
    box(53, 116, 11, 15, gold);
    oval(58, 124, 4, 5, wood);
    // Folded quilts
    for (int i = 0; i < 3; i++) {
      box(96, 134 - i * 14, 42, 13, [red, cream, teal][i], 6);
      diamond(117, 140 - i * 14, 6, gold);
    }
    // Dombra
    c.save();
    c.translate(292, 125);
    c.rotate(.31);
    box(-5, -91, 10, 74, wood);
    box(-7, -96, 14, 15, gold);
    oval(0, 0, 42, 57, wood);
    oval(0, -2, 36, 50, gold);
    oval(0, -7, 9, 10, wood);
    for (final x in [-1.5, 1.5]) {
      line(x, -88, x, 11, cream, 1);
    }
    line(-9, 11, 9, 11, wood, 3);
    c.restore();
    // Low table and bowls
    for (final x in [219.0, 285.0]) {
      box(x, 162, 7, 22, wood);
    }
    oval(254, 161, 101, 29, wood);
    oval(254, 156, 101, 27, gold);
    for (final x in [230.0, 250.0, 270.0]) {
      oval(x, 152, 17, 12, teal);
      oval(x, 148, 19, 7, cream);
      oval(x, 148, 14, 4, wood);
    }
    // Leather flask
    oval(43, 195, 42, 35, wood);
    box(35, 168, 16, 21, wood);
    box(32, 167, 22, 5, gold);
    diamond(43, 195, 12, gold);
    diamond(43, 195, 7, red);
  }

  @override
  bool shouldRepaint(_Interior oldDelegate) => false;
}
