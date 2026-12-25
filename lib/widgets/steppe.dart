import 'package:flutter/material.dart';
import 'barys_mascot.dart';

class Steppe extends StatelessWidget {
  const Steppe({super.key, this.goal = false});
  final bool goal;
  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: LayoutBuilder(
        builder: (context, box) {
          final size = (box.maxHeight * .55).clamp(80.0, box.maxWidth * .72);
          return Stack(
            fit: StackFit.expand,
            children: [
              AnimatedContainer(
                duration: still
                    ? Duration.zero
                    : const Duration(milliseconds: 650),
                color: goal ? const Color(0xffffdda1) : const Color(0xffa7dfda),
              ),
              AnimatedPositioned(
                duration: still
                    ? Duration.zero
                    : const Duration(milliseconds: 850),
                curve: Curves.easeInOutCubic,
                left: box.maxWidth * (goal ? 0.16 : .58),
                top: box.maxHeight * (goal ? 0.25 : .13),
                child: Container(
                  width: box.maxWidth * .26,
                  height: box.maxWidth * .26,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xfffff2bd),
                  ),
                ),
              ),
              const CustomPaint(painter: _Ridges()),
              Align(
                alignment: const Alignment(0, .62),
                child: AnimatedSwitcher(
                  duration: still
                      ? Duration.zero
                      : const Duration(milliseconds: 380),
                  child: BarysMascot(
                    key: ValueKey(goal),
                    size: size,
                    mood: goal ? BarysMood.celebrating : BarysMood.greeting,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Ridges extends CustomPainter {
  const _Ridges();
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 500, size.height / 600);
    void fill(Path path, int color) =>
        canvas.drawPath(path, Paint()..color = Color(color));
    fill(
      Path()
        ..moveTo(0, 220)
        ..lineTo(74, 152)
        ..lineTo(132, 207)
        ..lineTo(219, 116)
        ..lineTo(333, 248)
        ..lineTo(443, 176)
        ..lineTo(500, 210)
        ..lineTo(500, 600)
        ..lineTo(0, 600),
      0xff569f9e,
    );
    fill(
      Path()
        ..moveTo(149, 189)
        ..lineTo(219, 116)
        ..lineTo(290, 198)
        ..lineTo(232, 166)
        ..lineTo(216, 186)
        ..lineTo(204, 163),
      0xfff8f7e2,
    );
    fill(
      Path()
        ..moveTo(0, 212)
        ..quadraticBezierTo(200, 390, 500, 241)
        ..lineTo(500, 600)
        ..lineTo(0, 600),
      0xff247976,
    );
    fill(
      Path()
        ..moveTo(0, 360)
        ..quadraticBezierTo(180, 414, 500, 302)
        ..lineTo(500, 600)
        ..lineTo(0, 600),
      0xff96bd74,
    );
    fill(
      Path()
        ..moveTo(0, 400)
        ..quadraticBezierTo(290, 364, 500, 480)
        ..lineTo(500, 600)
        ..lineTo(0, 600),
      0xffebbd65,
    );
    fill(
      Path()
        ..moveTo(0, 479)
        ..quadraticBezierTo(210, 578, 500, 442)
        ..lineTo(500, 600)
        ..lineTo(0, 600),
      0xff126158,
    );
    for (final x in [12, 46, 75, 405, 450, 482]) {
      final y = 504.0 + (x % 5) * 19;
      fill(
        Path()
          ..moveTo(x.toDouble(), y)
          ..quadraticBezierTo(x - 30, y - 90, x + 8, y - 117)
          ..quadraticBezierTo(x + 21, y - 35, x.toDouble(), y),
        0xff084942,
      );
    }
  }

  @override
  bool shouldRepaint(_Ridges oldDelegate) => false;
}
