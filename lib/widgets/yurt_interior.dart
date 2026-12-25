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

  // Normalized bounds in assets/yurt.png, in the same order as the exhibit labels.
  static const zones = [
    Rect.fromLTRB(.34, .56, .67, .8),
    Rect.fromLTRB(0, .49, .28, .74),
    Rect.fromLTRB(.74, .23, .89, .62),
    Rect.fromLTRB(.16, .81, .94, 1),
    Rect.fromLTRB(.09, .29, .35, .49),
    Rect.fromLTRB(.7, .62, 1, .81),
    Rect.fromLTRB(.01, .59, .15, .9),
    Rect.fromLTRB(.35, .22, .73, .55),
  ];
  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 1.5,
    child: LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth, h = box.maxHeight;
        return Stack(
          children: [
            Positioned.fill(
              child: Image.asset(
                'assets/yurt.png',
                fit: BoxFit.cover,
                excludeFromSemantics: true,
              ),
            ),
            if (lit)
              Positioned(
                left: w * .45,
                top: h * .495,
                child: HearthFireIcon(active: true, size: w * .1),
              ),
            for (final (i, r) in zones.indexed)
              Positioned(
                left: r.left * w,
                top: r.top * h,
                width: r.width * w,
                height: r.height * h,
                child: Semantics(
                  button: true,
                  label: labels[i],
                  selected: i == active,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onSelect(i),
                    child: Center(
                      child: AnimatedScale(
                        scale: active == i ? 1 : 0,
                        duration: const Duration(milliseconds: 180),
                        child: Container(
                          width: 17,
                          height: 17,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color(0xff228442),
                            border: Border.all(color: Colors.white, width: 3),
                            boxShadow: const [
                              BoxShadow(color: Colors.black38, blurRadius: 5),
                            ],
                          ),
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
