import 'package:flutter/services.dart';

class PhoneFormatter extends TextInputFormatter {
  const PhoneFormatter();
  static const mask = '+7 (___) ___-__-__';
  static final complete = RegExp(r'^\+7 \(\d{3}\) \d{3}-\d{2}-\d{2}$');
  static final nonDigit = RegExp(r'\D');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text;
    if (text == '+' && oldValue.text.isEmpty) return newValue;
    if ((oldValue.text.isEmpty || oldValue.text == '+') &&
        (text == '+7' || text == '8')) {
      return const TextEditingValue(
        text: '+7 (',
        selection: TextSelection.collapsed(offset: 4),
      );
    }
    final caret = newValue.selection.isValid
        ? newValue.selection.extentOffset
        : text.length;
    var digits = text.replaceAll(nonDigit, '');
    var before = text.substring(0, caret).replaceAll(nonDigit, '').length;
    if (digits.isEmpty) return TextEditingValue.empty;
    final prefix =
        text.trimLeft().startsWith('+7') ||
        (digits.length == 11 &&
            (digits.startsWith('7') || digits.startsWith('8')));
    if (prefix) {
      digits = digits.substring(1);
      before--;
    }
    if (digits.isEmpty) return TextEditingValue.empty;
    // Backspacing across a separator also removes the preceding digit.
    if (oldValue.selection.isCollapsed &&
        oldValue.text.length == text.length + 1 &&
        oldValue.selection.extentOffset == caret + 1 &&
        before > 0 &&
        oldValue.text.replaceAll(nonDigit, '') == '7$digits') {
      digits = digits.replaceRange(before - 1, before, '');
      before--;
    }
    final out = StringBuffer('+7 (');
    var offset = 4;
    for (var i = 0; i < digits.length && i < 10; i++) {
      if (i == 3) out.write(') ');
      if (i == 6 || i == 8) out.write('-');
      out.write(digits[i]);
      if (i < before) offset = out.length;
    }
    return TextEditingValue(
      text: out.toString(),
      selection: TextSelection.collapsed(offset: offset),
    );
  }
}
