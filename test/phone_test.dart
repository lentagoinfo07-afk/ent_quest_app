import 'package:ent_quest_app/widgets/phone_formatter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/services.dart';

void main() {
  const f = PhoneFormatter();
  TextEditingValue val(String s) => TextEditingValue(
    text: s,
    selection: TextSelection.collapsed(offset: s.length),
  );
  test('typing, paste and backspace', () {
    const expected = '+7 (701) 234-56-78';
    var input = TextEditingValue.empty;
    for (final digit in '7012345678'.split('')) {
      input = f.formatEditUpdate(input, val(input.text + digit));
    }
    expect(input.text, expected);
    for (final number in ['+77012345678', '87012345678']) {
      var result = TextEditingValue.empty;
      for (final digit in number.split('')) {
        result = f.formatEditUpdate(result, val(result.text + digit));
      }
      expect(result.text, expected);
    }
    for (final s in [
      '87012345678',
      '7012345678',
      '+7 701 234 56 78',
      expected,
    ]) {
      expect(f.formatEditUpdate(TextEditingValue.empty, val(s)).text, expected);
    }
    expect(
      f.formatEditUpdate(val('+7 (701) 234-5'), val('+7 (701) 234-')).text,
      '+7 (701) 234',
    );
    expect(f.formatEditUpdate(input, val('${expected}9')).text, expected);
    expect(PhoneFormatter.complete.hasMatch(expected), true);
    expect(PhoneFormatter.complete.hasMatch('+7 (701)'), false);
  });
}
