import 'studio_language.dart';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'studio_shell.dart';

String number(int n) => n.toString().replaceAllMapped(
  RegExp(r'(\d)(?=(\d{3})+$)'),
  (m) => '${m[1]}\u202f',
);

class CourseBanner extends StatelessWidget {
  const CourseBanner({
    super.key,
    required this.questions,
    required this.lessons,
    required this.sections,
  });
  final int questions, lessons, sections;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final small = box.maxWidth < 610;
      final art = box.maxWidth >= 480;
      final width = small ? 146.0 : box.maxWidth * .40;
      return ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          alignment: Alignment.centerLeft,
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xff0d493c),
                      Color(0xff12604e),
                      Color(0xff5ca88a),
                    ],
                    stops: [0, .57, 1],
                  ),
                ),
                child: CustomPaint(
                  painter: _Steppe(art ? width : box.maxWidth * .55),
                ),
              ),
            ),
            if (!art)
              const Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Color(0x00094136),
                        Color(0x99094136),
                        Color(0x00094136),
                      ],
                      stops: [0.3, 0.72, 1],
                    ),
                  ),
                ),
              ),
            if (art)
              Positioned(
                right: width * .16,
                bottom: 4,
                top: 7,
                child: Image.asset(
                  'assets/mascot/barys_greeting.png',
                  width: small ? 110 : 156,
                  fit: BoxFit.contain,
                  excludeFromSemantics: true,
                ),
              ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                small ? 18 : 28,
                small ? 17 : 22,
                art ? width * .87 : 16,
                small ? 20 : 26,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.layers_outlined, color: lime, size: 18),
                      SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          context.tr('Материалы курса', 'Курс материалдары'),
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: small ? 15 : 20),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Row(
                      children: [
                        for (final (i, v) in [
                          (questions, context.tr('Вопросы', 'Сұрақтар')),
                          (lessons, context.tr('Уроки', 'Сабақтар')),
                          (sections, context.tr('Разделы', 'Бөлімдер')),
                        ].indexed) ...[
                          if (i > 0)
                            Container(
                              height: 48,
                              width: 1,
                              margin: EdgeInsets.symmetric(
                                horizontal: small ? 18 : 30,
                              ),
                              color: Colors.white24,
                            ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                number(v.$1),
                                style: TextStyle(
                                  color: i == 0 ? lime : Colors.white,
                                  fontSize: small ? 32 : 42,
                                  height: 1.06,
                                  letterSpacing: -1.3,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                v.$2,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: .9),
                                  fontSize: 15,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );
}

class _Steppe extends CustomPainter {
  const _Steppe(this.width);
  final double width;
  @override
  void paint(Canvas c, Size s) {
    final w = width, h = s.height;
    c.translate(s.width - w, 0);
    final paint = Paint();
    void shape(int color, List<double> points) {
      final p = Path()..moveTo(w * points[0], h * points[1]);
      for (int i = 2; i < points.length; i += 2) {
        p.lineTo(w * points[i], h * points[i + 1]);
      }
      c.drawPath(p..close(), paint..color = Color(color));
    }

    final sun = Offset(w * .79, h * .41);
    c.drawCircle(sun, h * .30, paint..color = const Color(0x20fff6b0));
    c.drawCircle(sun, h * .232, paint..color = const Color(0xffffdb8d));
    for (final (x, y) in [
      (.34, .21),
      (.19, .39),
      (.9, .16),
      (.12, .15),
      (.98, .30),
    ]) {
      final d = h * .031;
      final p = Path()
        ..moveTo(x * w, y * h - d)
        ..relativeLineTo(d * .25, d * .72)
        ..relativeLineTo(d * .55, d * .28)
        ..relativeLineTo(-d * .55, d * .25)
        ..relativeLineTo(-d * .25, d * .75)
        ..relativeLineTo(-d * .25, -d * .75)
        ..relativeLineTo(-d * .55, -d * .25)
        ..relativeLineTo(d * .55, -d * .28)
        ..close();
      c.drawPath(p, paint..color = const Color(0x99e5ffd4));
    }
    shape(0xff65a98c, [
      -.10,
      1,
      .24,
      .54,
      .3,
      .57,
      .46,
      .23,
      .7,
      .61,
      .83,
      .4,
      1,
      .66,
      1,
      1,
    ]);
    shape(0xffc3e4c2, [
      .34,
      .485,
      .46,
      .23,
      .60,
      .45,
      .52,
      .4,
      .498,
      .44,
      .46,
      .343,
      .444,
      .39,
      .41,
      .383,
    ]);
    shape(0xff39856f, [
      -.24,
      1,
      .15,
      .65,
      .26,
      .49,
      .49,
      .78,
      .7,
      .51,
      .79,
      .58,
      1,
      .30,
      1,
      1,
    ]);
    shape(0xff236d58, [
      -.29,
      1,
      .07,
      .82,
      .31,
      .60,
      .55,
      .82,
      .75,
      .68,
      1,
      .5,
      1,
      1,
    ]);
    shape(0xff155340, [
      -.35,
      1,
      .12,
      .88,
      .33,
      .86,
      .51,
      .77,
      .7,
      .91,
      1,
      .67,
      1,
      1,
    ]);
    for (final (x, y, k) in [
      (.16, .92, .18),
      (.22, .89, .24),
      (.26, .89, .15),
      (.885, .85, .24),
      (.94, .8, .34),
      (.995, .79, .23),
    ]) {
      for (int i = 0; i < 3; i++) {
        final half = (.1 + .035 * i) * k * h / w;
        final start = y - k + i * k * .21;
        shape(0xff104b3b, [
          x,
          start,
          x - half,
          start + k * .56,
          x + half,
          start + k * .56,
        ]);
      }
    }
    final path = Path()
      ..moveTo(-.45 * w, h)
      ..quadraticBezierTo(.1 * w, .90 * h, .39 * w, .88 * h)
      ..quadraticBezierTo(.8 * w, .99 * h, w, .73 * h)
      ..lineTo(w, h)
      ..close();
    c.drawPath(path, paint..color = const Color(0xff103e33));
    final rect = Rect.fromLTWH(-.5 * w, 0, 1.5 * w, h);
    c.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          colors: [const Color(0xff105443), const Color(0x00105443)],
          stops: [0, math.min(.62, 142 / w)],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_Steppe old) => width != old.width;
}
