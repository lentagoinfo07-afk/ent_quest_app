import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/qadam_theme.dart';

class LifeGlyph extends StatefulWidget {
  const LifeGlyph({super.key, required this.count});
  final int count;
  @override
  State<LifeGlyph> createState() => _LifeState();
}

class _LifeState extends State<LifeGlyph> with SingleTickerProviderStateMixin {
  late final ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 620),
    value: 1,
  );
  @override
  void didUpdateWidget(LifeGlyph old) {
    super.didUpdateWidget(old);
    if (widget.count < old.count) ctrl.forward(from: 0);
  }

  @override
  void dispose() {
    ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final heart = Icon(
      Icons.favorite_rounded,
      size: 17,
      color: context.qc.danger,
    );
    if (MediaQuery.disableAnimationsOf(context)) return heart;
    return AnimatedBuilder(
      animation: ctrl,
      builder: (_, child) {
        final t = ctrl.value;
        if (t == 1) return heart;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Transform.scale(
              scale: Curves.easeOutBack.transform(
                ((t - .48) / .52).clamp(0.0, 1.0),
              ),
              child: heart,
            ),
            for (final side in [-1, 1])
              Transform.translate(
                offset: Offset(side * 12 * t, 30 * t * t - 17 * t),
                child: Transform.rotate(
                  angle: side * t * .85,
                  child: Opacity(
                    opacity: 1 - t,
                    child: ClipPath(clipper: _Crack(side), child: heart),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _Crack extends CustomClipper<Path> {
  const _Crack(this.side);
  final int side;
  @override
  Path getClip(Size s) {
    final w = s.width, x = side < 0 ? 0.0 : w;
    return Path()
      ..moveTo(x, 0)
      ..lineTo(.5 * w, 0)
      ..lineTo(.41 * w, .46 * w)
      ..lineTo(.59 * w, .52 * w)
      ..lineTo(.5 * w, w)
      ..lineTo(x, w)
      ..close();
  }

  @override
  bool shouldReclip(_Crack old) => old.side != side;
}

class LessonGlyph extends StatefulWidget {
  const LessonGlyph({super.key, required this.open, required this.done});
  final bool open, done;
  @override
  State<LessonGlyph> createState() => _LessonState();
}

class _LessonState extends State<LessonGlyph>
    with SingleTickerProviderStateMixin {
  late final ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 950),
    value: 1,
  );
  bool pending = false;
  @override
  void didUpdateWidget(LessonGlyph old) {
    super.didUpdateWidget(old);
    if (!old.open && widget.open) pending = true;
  }

  @override
  void dispose() {
    ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (pending &&
        TickerMode.valuesOf(context).enabled &&
        ModalRoute.isCurrentOf(context) != false) {
      pending = false;
      if (!MediaQuery.disableAnimationsOf(context)) ctrl.forward(from: 0);
    }
    final icon = Icon(
      !widget.open
          ? Icons.lock_rounded
          : widget.done
          ? Icons.check_rounded
          : Icons.play_arrow_rounded,
      color: widget.open ? Colors.white : context.qc.inkSubtle,
      size: 22,
    );
    return AnimatedBuilder(
      animation: ctrl,
      child: icon,
      builder: (_, child) {
        final t = ctrl.value;
        if (t == 1) return child!;
        if (t > .65) {
          return Transform.scale(
            scale: Curves.easeOutBack.transform((t - .65) / .35),
            child: child,
          );
        }
        return Transform.rotate(
          angle: t < .3 ? .18 * math.sin(t * 36) : 0,
          child: Transform.translate(
            offset: Offset(0, -7 * math.sin(t * math.pi)),
            child: Icon(
              t < .3 ? Icons.lock_rounded : Icons.lock_open_rounded,
              color: Colors.white,
              size: 22,
            ),
          ),
        );
      },
    );
  }
}
