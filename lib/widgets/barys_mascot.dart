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
    duration: const Duration(seconds: 4),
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
    final art = Image.asset(
      BarysMascot.assetFor(mood),
      width: size,
      height: size,
      fit: BoxFit.contain,
      gaplessPlayback: true,
    );
    final still = !widget.animate || MediaQuery.disableAnimationsOf(context);
    final body = still
        ? art
        : RepaintBoundary(
            child: AnimatedBuilder(
              animation: clock,
              child: art,
              builder: (_, child) {
                final t = clock.value * 2 * math.pi;
                final jump = mood == BarysMood.celebrating;
                final blink = clock.value > .89 && clock.value < .934;
                return Transform.translate(
                  offset: Offset(
                    0,
                    jump
                        ? -size * .085 * math.sin(4 * t).abs()
                        : -size * .012 * math.sin(t * 2),
                  ),
                  child: Transform.scale(
                    alignment: Alignment.bottomCenter,
                    scale: mood == BarysMood.sleeping
                        ? 1 + .015 * math.sin(t)
                        : 1,
                    child: mood != BarysMood.greeting
                        ? child
                        : Stack(
                            clipBehavior: Clip.none,
                            children: [
                              ClipPath(
                                clipper: const _Tail(false),
                                child: child,
                              ),
                              Transform.rotate(
                                angle: .105 * math.sin(t * 2),
                                alignment: const Alignment(.62, .38),
                                child: ClipPath(
                                  clipper: const _Tail(true),
                                  child: child,
                                ),
                              ),
                              if (blink)
                                Positioned(
                                  left: size * .292,
                                  top: size * .212,
                                  width: size * .114,
                                  height: size * .105,
                                  child: CustomPaint(painter: _Lid()),
                                ),
                            ],
                          ),
                  ),
                );
              },
            ),
          );
    return widget.interactive ? GestureDetector(onTap: tap, child: body) : body;
  }
}

class _Tail extends CustomClipper<Path> {
  const _Tail(this.tail);
  final bool tail;
  @override
  Path getClip(Size size) {
    final w = size.width;
    final path = Path()
      ..moveTo(w * .735, w * .37)
      ..lineTo(w, w * .37)
      ..lineTo(w, w * .69)
      ..lineTo(w * .75, w * .69)
      ..close();
    return tail
        ? path
        : Path.combine(
            PathOperation.difference,
            Path()..addRect(Offset.zero & size),
            path,
          );
  }

  @override
  bool shouldReclip(_Tail old) => old.tail != tail;
}

class _Lid extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    final w = s.width;
    c.drawOval(Offset.zero & s, Paint()..color = const Color(0xfff7eede));
    c.drawPath(
      Path()
        ..moveTo(.13 * w, .59 * w)
        ..quadraticBezierTo(.44 * w, .2 * w, .88 * w, .57 * w),
      Paint()
        ..color = const Color(0xff37271e)
        ..strokeWidth = .13 * w
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(_Lid old) => false;
}
