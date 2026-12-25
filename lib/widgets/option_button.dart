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
  });

  final int index;
  final String label;
  final bool selected;
  final bool isCorrectAnswer;
  final bool isWrongPicked;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final qc = context.qc;
    final flat = FlatControls.of(context);
    var bg = qc.surface;
    var border = qc.border;
    var lip = qc.borderStrong;
    var keyBg = qc.surfaceSoft;
    var keyInk = qc.inkMuted;

    if (selected) {
      bg = qc.mathSoft;
      border = qc.math;
      lip = qc.mathLip;
      keyBg = qc.math;
      keyInk = Colors.white;
    } else if (isCorrectAnswer) {
      bg = qc.accentSoft;
      border = qc.accent;
      lip = qc.accentLip;
      keyBg = qc.accent;
      keyInk = Colors.white;
    } else if (isWrongPicked) {
      bg = qc.dangerSoft;
      border = qc.danger;
      lip = qc.dangerLip;
      keyBg = qc.danger;
      keyInk = Colors.white;
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.only(bottom: flat ? 0 : 3),
        decoration: BoxDecoration(
          color: flat ? null : lip,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: border, width: 1.5),
          ),
          child: Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: keyBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.center,
                child: Text(
                  '${index + 1}',
                  style: monoStyle(size: 12, color: keyInk),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    height: 1.3,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
