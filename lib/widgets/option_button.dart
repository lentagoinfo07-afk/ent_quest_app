import 'package:flutter/material.dart';
import '../theme/qadam_theme.dart';

class OptionButton extends StatelessWidget {
  const OptionButton({
    super.key,
    required this.index,
    required this.label,
    required this.selected,
    required this.isCorrectAnswer,
    required this.isWrongPicked,
    required this.onTap,
    this.showWrongPick = false,
  });

  final int index;
  final String label;
  final bool showWrongPick;
  final bool selected;
  final bool isCorrectAnswer;
  final bool isWrongPicked;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final qc = context.qc;

    final active = selected || isCorrectAnswer || isWrongPicked;
    final color = isCorrectAnswer
        ? qc.accent
        : isWrongPicked
        ? qc.danger
        : qc.math;
    final radius = BorderRadius.circular(18);
    return Semantics(
      checked: selected || isWrongPicked || (isCorrectAnswer && !showWrongPick),
      inMutuallyExclusiveGroup: true,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        decoration: BoxDecoration(
          color: active
              ? Color.alphaBlend(color.withValues(alpha: .09), qc.surface)
              : qc.surface,
          borderRadius: radius,
          border: Border.all(
            color: active ? color : qc.border,
            width: active ? 2 : 1,
          ),
          boxShadow: FlatControls.of(context)
              ? null
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: .035),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            child: Container(
              constraints: const BoxConstraints(minHeight: 60),
              padding: EdgeInsets.symmetric(
                horizontal: active ? 11 : 12,
                vertical: active ? 10 : 11,
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 17,
                    backgroundColor: active ? color : qc.surfaceSoft,
                    child: Text(
                      String.fromCharCode(65 + index),
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: active
                            ? ThemeData.estimateBrightnessForColor(color) ==
                                      Brightness.dark
                                  ? Colors.white
                                  : Colors.black
                            : qc.inkMuted,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      label,
                      style: TextStyle(
                        color: qc.ink,
                        fontSize: 16,
                        height: 1.38,
                        fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    isCorrectAnswer
                        ? Icons.check_circle_rounded
                        : isWrongPicked
                        ? Icons.cancel_rounded
                        : selected
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_unchecked_rounded,
                    color: active ? color : qc.borderStrong,
                    size: 22,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
