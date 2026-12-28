import 'studio_language.dart';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'studio_shell.dart';

class StudioSignIn extends StatelessWidget {
  const StudioSignIn({super.key, required this.google, required this.apple});
  final VoidCallback? google, apple;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xffffe8ed), Color(0xffefecff), Color(0xffbec8ff)],
        ),
      ),
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, b) {
            final wide = b.maxWidth >= 850;
            final pad = wide ? 48.0 : 26.0;
            final art = ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: SizedBox(
                height: wide ? 510 : 224,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    const CustomPaint(painter: _Sky()),
                    Positioned(
                      top: wide ? 30 : 18,
                      left: wide ? 30 : 18,
                      child: Row(
                        children: [
                          const Icon(
                            Icons.stairs_rounded,
                            size: 32,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 9),
                          Text(
                            'Qadam Studio',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: wide ? 23 : 19,
                              letterSpacing: -.7,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Align(
                      alignment: const Alignment(0, .77),
                      child: FractionallySizedBox(
                        heightFactor: wide ? 0.56 : .66,
                        child: Image.asset(
                          'assets/mascot/barys_greeting.png',
                          excludeFromSemantics: true,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
            final form = Padding(
              padding: EdgeInsets.symmetric(
                horizontal: pad,
                vertical: wide ? 38 : 28,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Align(
                    alignment: Alignment.centerRight,
                    child: StudioLanguageButton(),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    context.tr('Вход в студию', 'Студияға кіру'),
                    style: TextStyle(
                      fontSize: wide ? 35 : 28,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1.2,
                      color: ink,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    google == null
                        ? context.tr(
                            'Подключение к Supabase не настроено.',
                            'Supabase байланысы бапталмаған.',
                          )
                        : context.tr(
                            'Выберите аккаунт редактора, чтобы управлять курсами и смотреть статистику.',
                            'Курстарды басқару және статистиканы көру үшін редактор аккаунтын таңдаңыз.',
                          ),
                    style: const TextStyle(
                      color: muted,
                      fontSize: 15,
                      height: 1.5,
                    ),
                  ),
                  SizedBox(height: wide ? 34 : 24),
                  _button(
                    context.tr('Войти через Google', 'Google арқылы кіру'),
                    google,
                    const SizedBox.square(
                      dimension: 21,
                      child: CustomPaint(painter: _GoogleGlyph()),
                    ),
                    false,
                  ),
                  const SizedBox(height: 12),
                  _button(
                    context.tr('Войти через Apple ID', 'Apple ID арқылы кіру'),
                    apple,
                    const Icon(Icons.apple, size: 25, color: panel),
                    true,
                  ),
                  SizedBox(height: wide ? 34 : 24),
                  const Divider(height: 1, color: line),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Icon(Icons.lock_outline_rounded, size: 17, color: pine),
                      SizedBox(width: 9),
                      Expanded(
                        child: Text(
                          context.tr(
                            'Доступ только для редакторов Qadam',
                            'Тек Qadam редакторларына арналған',
                          ),
                          style: TextStyle(fontSize: 13, color: muted),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: b.maxHeight),
                child: Center(
                  child: Container(
                    constraints: BoxConstraints(maxWidth: wide ? 976 : 460),
                    margin: const EdgeInsets.all(16),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: panel,
                      borderRadius: BorderRadius.circular(33),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x20282577),
                          offset: Offset(0, 26),
                          blurRadius: 68,
                        ),
                      ],
                    ),
                    child: wide
                        ? Row(
                            children: [
                              Expanded(child: art),
                              Expanded(child: form),
                            ],
                          )
                        : Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [art, form],
                          ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    ),
  );
  Widget _button(
    String label,
    VoidCallback? tap,
    Widget icon,
    bool dark,
  ) => FilledButton(
    onPressed: tap,
    style: FilledButton.styleFrom(
      minimumSize: const Size(0, 56),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
      backgroundColor: dark ? ink : panel,
      foregroundColor: dark ? panel : ink,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      side: BorderSide(color: dark ? ink : const Color(0xffd8dbe8)),
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        icon,
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            label,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    ),
  );
}

class _Sky extends CustomPainter {
  const _Sky();
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final paint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xff3436df), Color(0xff777efe), Color(0xffffc5c2)],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, paint);
    paint.shader = null;
    final center = Offset(w * .5, h * .61);
    final r = math.min(w * .31, h * .32);
    for (int i = 3; i >= 1; i--) {
      paint.color = Colors.white.withValues(alpha: i == 1 ? 0.91 : .12);
      canvas.drawCircle(center, r * (1 + (i - 1) * .24), paint);
    }
    for (final (x, y, s) in [
      (.18, .38, 8.0),
      (.76, .22, 7.0),
      (.88, .48, 5.0),
      (.30, .27, 4.0),
      (.10, .55, 4.0),
      (.85, .12, 3.0),
    ]) {
      canvas.save();
      canvas.translate(x * w, y * h);
      canvas.drawPath(
        Path()
          ..moveTo(0, -s)
          ..quadraticBezierTo(0, 0, s, 0)
          ..quadraticBezierTo(0, 0, 0, s)
          ..quadraticBezierTo(0, 0, -s, 0)
          ..quadraticBezierTo(0, 0, 0, -s),
        paint,
      );
      canvas.restore();
    }
    for (final (color, points) in [
      (0xff8585f3, [(0.0, .63), (.2, .49), (.48, .77), (.78, .47), (1.0, .64)]),
      (0xff565be5, [(0.0, .57), (.24, .74), (.4, .66), (.64, .82), (1.0, .55)]),
      (0xff363bc5, [(0.0, .74), (.35, .85), (.64, .92), (1.0, .67)]),
    ]) {
      final p = Path()..moveTo(0, h);
      for (final (x, y) in points) {
        p.lineTo(x * w, y * h);
      }
      canvas.drawPath(
        p
          ..lineTo(w, h)
          ..close(),
        paint..color = Color(color),
      );
    }
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * .5, h * .97),
        width: w * 1.5,
        height: h * .26,
      ),
      paint..color = const Color(0xff242997),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * .5, h * .92),
        width: r * 1.45,
        height: h * .045,
      ),
      paint..color = const Color(0x550a115b),
    );
  }

  @override
  bool shouldRepaint(_Sky oldDelegate) => false;
}

class _GoogleGlyph extends CustomPainter {
  const _GoogleGlyph();
  @override
  void paint(Canvas c, Size s) {
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    final ring = Rect.fromCircle(center: s.center(Offset.zero), radius: 8.3);
    for (final (color, start, end) in [
      (0xff4285f4, -10, 43),
      (0xff34a853, 43, 154),
      (0xfffbbc05, 154, 206),
      (0xffea4335, 206, 315),
    ]) {
      c.drawArc(
        ring,
        start * math.pi / 180,
        (end - start) * math.pi / 180,
        false,
        p..color = Color(color),
      );
    }
    c.drawLine(
      s.center(Offset.zero),
      Offset(s.width - 1, s.height / 2),
      p..color = const Color(0xff4285f4),
    );
  }

  @override
  bool shouldRepaint(_GoogleGlyph oldDelegate) => false;
}
