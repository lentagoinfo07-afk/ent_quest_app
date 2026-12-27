import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

enum BarysMood { greeting, celebrating, sad, sleeping }

/// Qadam's baby snow leopard cub mascot (`Барыс`) with 4 expressive states.
class BarysMascot extends StatefulWidget {
  const BarysMascot({
    super.key,
    required this.mood,
    this.size = 112,
    this.animate = true,
    this.interactive = true,
  });

  final BarysMood mood;
  final double size;
  final bool animate, interactive;

  static String assetFor(BarysMood mood) => switch (mood) {
    BarysMood.greeting => 'assets/mascot/barys_greeting.png',
    BarysMood.celebrating => 'assets/mascot/barys_celebrating.png',
    BarysMood.sad => 'assets/mascot/barys_sad.png',
    BarysMood.sleeping => 'assets/mascot/barys_sleeping.png',
  };

  @override
  State<BarysMascot> createState() => _BarysMascotState();
}

class _BarysMascotState extends State<BarysMascot>
    with SingleTickerProviderStateMixin {
  late final clock = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 12),
  );
  Timer? idle, reset;
  bool asleep = false;
  int taps = 0;
  BarysMood? reaction;
  @override
  void initState() {
    super.initState();
    GestureBinding.instance.pointerRouter.addGlobalRoute(activity);
    arm();
  }

  void arm() {
    idle?.cancel();
    idle = Timer(
      const Duration(seconds: 45),
      () => setState(() => asleep = true),
    );
  }

  void activity(PointerEvent e) {
    if (e is! PointerDownEvent &&
        e is! PointerSignalEvent &&
        e is! PointerMoveEvent) {
      return;
    }
    if (asleep) setState(() => asleep = false);
    arm();
  }

  void tap() {
    reset?.cancel();
    setState(() {
      final current = reaction ?? widget.mood;
      const poses = [
        BarysMood.celebrating,
        BarysMood.greeting,
        BarysMood.sleeping,
      ];
      do {
        reaction = poses[taps++ % poses.length];
      } while (reaction == current);
    });
    reset = Timer(
      const Duration(milliseconds: 1350),
      () => setState(() => reaction = null),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.animate && !MediaQuery.disableAnimationsOf(context)) {
      if (!clock.isAnimating) clock.repeat();
    } else {
      clock.stop();
    }
  }

  @override
  void didUpdateWidget(BarysMascot old) {
    super.didUpdateWidget(old);
    if (old.mood != widget.mood) {
      reaction = null;
      asleep = false;
      arm();
    }
    if (old.animate != widget.animate) {
      if (widget.animate && !MediaQuery.disableAnimationsOf(context)) {
        clock.repeat();
      } else {
        clock.stop();
      }
    }
  }

  @override
  void dispose() {
    GestureBinding.instance.pointerRouter.removeGlobalRoute(activity);
    idle?.cancel();
    reset?.cancel();
    clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mood = reaction ?? (asleep ? BarysMood.sleeping : widget.mood);
    final size = widget.size;
    final still = !widget.animate || MediaQuery.disableAnimationsOf(context);
    final art = Image.asset(
      BarysMascot.assetFor(mood),
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
      gaplessPlayback: true,
    );
    final body = SizedBox.square(
      dimension: size,
      child: still
          ? art
          : RepaintBoundary(
              child: AnimatedBuilder(
                animation: clock,
                child: art,
                builder: (_, child) {
                  final seconds = clock.value * 12;
                  final breath = math.sin(seconds * math.pi * 2 / 3);
                  if (mood == BarysMood.greeting) {
                    return FittedBox(
                      child: SizedBox(
                        width: 406,
                        height: 421,
                        child: _Greeting(
                          seconds: seconds,
                          breath: breath,
                          art: child!,
                        ),
                      ),
                    );
                  }
                  final asleep = mood == BarysMood.sleeping;
                  final happy = mood == BarysMood.celebrating;
                  final jump = happy
                      ? math.sin(seconds * math.pi * 2).abs()
                      : 0.0;
                  return Transform.translate(
                    offset: Offset(0, -size * .075 * jump),
                    child: Transform.scale(
                      alignment: Alignment.bottomCenter,
                      scaleX: 1 + (happy ? .04 * (1 - jump) : -.008 * breath),
                      scaleY:
                          1 +
                          (happy
                              ? .06 * (jump - .6)
                              : (asleep ? .035 : .019) * breath),
                      child: child,
                    ),
                  );
                },
              ),
            ),
    );
    return widget.interactive
        ? GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: tap,
            child: body,
          )
        : body;
  }
}

// Rig coordinates are in the original 406 × 421 illustration. Rotate the
// limbs behind the vest so the shoulder and tail root stay covered.
enum _Part { tail, paw, vest, head }

class _Silhouette extends CustomClipper<Path> {
  const _Silhouette(this.part);
  final _Part part;
  static final tail = Path()
    ..moveTo(262, 303)
    ..lineTo(280, 297)
    ..lineTo(309, 257)
    ..lineTo(306, 164)
    ..lineTo(388, 164)
    ..lineTo(388, 210)
    ..lineTo(373, 234)
    ..lineTo(373, 287)
    ..lineTo(354, 319)
    ..lineTo(318, 345)
    ..lineTo(266, 345)
    ..close();
  static final paw = Path()
    ..moveTo(0, 112)
    ..lineTo(82, 112)
    ..lineTo(87, 159)
    ..lineTo(99, 172)
    ..lineTo(129, 184)
    ..lineTo(139, 184)
    ..lineTo(119, 241)
    ..lineTo(77, 241)
    ..lineTo(12, 178)
    ..lineTo(12, 129)
    ..close();
  static final head = Path()
    ..moveTo(78, 0)
    ..lineTo(322, 0)
    ..lineTo(322, 92)
    ..lineTo(300, 119)
    ..lineTo(303, 151)
    ..lineTo(283, 174)
    ..lineTo(248, 192)
    ..quadraticBezierTo(224, 196, 218, 198)
    ..quadraticBezierTo(204, 212, 183, 214)
    ..lineTo(170, 228)
    ..lineTo(160, 224)
    ..lineTo(161, 215)
    ..lineTo(151, 215)
    ..lineTo(153, 204)
    ..lineTo(143, 191)
    ..lineTo(126, 185)
    ..lineTo(100, 174)
    ..lineTo(83, 153)
    ..close();
  static final vest = Path()
    ..moveTo(135, 182)
    ..lineTo(241, 182)
    ..lineTo(308, 210)
    ..lineTo(308, 279)
    ..lineTo(274, 300)
    ..lineTo(261, 304)
    ..lineTo(263, 345)
    ..lineTo(286, 377)
    ..lineTo(282, 400)
    ..lineTo(211, 400)
    ..lineTo(187, 353)
    ..lineTo(181, 350)
    ..lineTo(173, 391)
    ..lineTo(94, 395)
    ..lineTo(94, 358)
    ..lineTo(106, 339)
    ..lineTo(99, 244)
    ..lineTo(114, 241)
    ..close();
  @override
  Path getClip(Size size) => switch (part) {
    _Part.tail => tail,
    _Part.paw => paw,
    _Part.vest => vest,
    _Part.head => head,
  };
  @override
  bool shouldReclip(_Silhouette old) => old.part != part;
}

class _Greeting extends StatelessWidget {
  const _Greeting({
    required this.seconds,
    required this.breath,
    required this.art,
  });
  final double seconds, breath;
  final Widget art;

  // Zero velocity at each end of the motion avoids a snap at the loop seam.
  double pulse(double start, double length) {
    final phase = ((seconds - start) / length).clamp(0.0, 1.0);
    return .5 - .5 * math.cos(phase * 2 * math.pi);
  }

  @override
  Widget build(BuildContext context) {
    final wave =
        pulse(.15, .56) +
        pulse(.71, .52) +
        pulse(1.23, .5) * .65 +
        pulse(6.35, .68) +
        pulse(7.03, .6);
    final tilt =
        pulse(.1, 1.9) - pulse(3.2, 1.7) + pulse(6.2, 1.7) - pulse(9, 2.4);
    final blink =
        pulse(1.86, .21) +
        pulse(4.5, .18) +
        pulse(4.81, .18) +
        pulse(8.2, .22) +
        pulse(11.14, .21);
    final sway = math.sin(seconds * math.pi * 2 / 2.4);
    Widget part(_Part id) => ClipPath(clipper: _Silhouette(id), child: art);
    return Stack(
      fit: StackFit.expand,
      clipBehavior: Clip.none,
      children: [
        Transform.rotate(
          origin: const Offset(262, 302),
          alignment: Alignment.topLeft,
          angle: .045 + .123 * sway + .04 * tilt,
          child: part(_Part.tail),
        ),
        Transform.scale(
          scaleY: 1 + .019 * breath,
          scaleX: 1 - .008 * breath,
          alignment: const Alignment(0, .86),
          child: Stack(
            fit: StackFit.expand,
            clipBehavior: Clip.none,
            children: [
              Transform.rotate(
                origin: const Offset(133, 184),
                alignment: Alignment.topLeft,
                angle: -.43 * wave - .018 * (1 + breath),
                child: part(_Part.paw),
              ),
              part(_Part.vest),
              Transform.rotate(
                origin: const Offset(184, 185),
                alignment: Alignment.topLeft,
                angle: .08 * tilt + .018 * breath,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    part(_Part.head),
                    if (blink > 0) CustomPaint(painter: _Blink(blink)),
                  ],
                ),
              ),
              if (wave > .05) CustomPaint(painter: _WaveMarks(wave)),
            ],
          ),
        ),
      ],
    );
  }
}

class _Blink extends CustomPainter {
  const _Blink(this.amount);
  final double amount;
  @override
  void paint(Canvas c, Size size) {
    final lid = Path()..addOval(const Rect.fromLTWH(118, 88, 46, 46));
    final y = 88 + 46 * amount;
    c.save();
    c.clipPath(lid);
    c.drawRect(
      Rect.fromLTRB(118, 88, 164, y),
      Paint()..color = const Color(0xfff7efdf),
    );
    if (amount > .38) {
      c.drawPath(
        Path()
          ..moveTo(123, y - 5 * amount)
          ..quadraticBezierTo(140, y - 22 * amount, 159, y - 6 * amount),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 5
          ..color = const Color(0xff36261d),
      );
    }
    c.restore();
  }

  @override
  bool shouldRepaint(_Blink old) => amount != old.amount;
}

class _WaveMarks extends CustomPainter {
  const _WaveMarks(this.wave);
  final double wave;
  @override
  void paint(Canvas c, Size size) {
    final pen = Paint()
      ..color = const Color(0xffffcd74).withValues(alpha: wave)
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    for (final angle in [-.68, -.08, .53]) {
      final dir = Offset(math.sin(angle), -math.cos(angle));
      final base = Offset(44, 145 + 31 * wave) + dir * 57;
      c.drawLine(base, base + dir * (8 + 10 * wave), pen);
    }
  }

  @override
  bool shouldRepaint(_WaveMarks old) => wave != old.wave;
}
