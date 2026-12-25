import 'package:flutter/material.dart';

enum BarysMood { greeting, celebrating, sad, sleeping }

/// Qadam's baby snow leopard cub mascot (`Барыс`) with 4 expressive states.
class BarysMascot extends StatefulWidget {
  const BarysMascot({
    super.key,
    required this.mood,
    this.size = 112,
    this.animate = true,
  });

  final BarysMood mood;
  final double size;
  final bool animate;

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
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: widget.mood == BarysMood.celebrating ? 650 : 1800),
    )..repeat(reverse: true);
  }

  @override
  void didUpdateWidget(covariant BarysMascot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.mood != widget.mood) {
      _ctrl.duration = Duration(
        milliseconds: widget.mood == BarysMood.celebrating ? 650 : 1800,
      );
      _ctrl
        ..reset()
        ..repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final disableAnim = MediaQuery.disableAnimationsOf(context) || !widget.animate;
    final img = ClipRRect(
      borderRadius: BorderRadius.circular(widget.size * 0.2),
      child: Image.asset(
        BarysMascot.assetFor(widget.mood),
        width: widget.size,
        height: widget.size,
        fit: BoxFit.contain,
      ),
    );

    if (disableAnim) return img;

    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, child) {
        final v = _ctrl.value;
        final dy = switch (widget.mood) {
          BarysMood.celebrating => -8.0 * Curves.easeOut.transform(v),
          BarysMood.greeting => -3.0 * Curves.easeInOut.transform(v),
          BarysMood.sad => 1.5 * v,
          BarysMood.sleeping => 0.0,
        };
        final scale = widget.mood == BarysMood.sleeping ? 1.0 + (0.02 * v) : 1.0;
        return Transform.translate(
          offset: Offset(0, dy),
          child: Transform.scale(scale: scale, child: child),
        );
      },
      child: img,
    );
  }
}
