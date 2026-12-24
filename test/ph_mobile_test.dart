// Philippine mobile numbers in the mobile and GCash boxes (Ken, 2026-12-23).
import 'package:d_garments_app/core/format/ph_mobile.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TextEditingValue v(String text, [int? cursor]) => TextEditingValue(
    text: text,
    selection: TextSelection.collapsed(offset: cursor ?? text.length),
  );
  TextEditingValue type(TextEditingValue value) =>
      const PhMobileFormatter().formatEditUpdate(TextEditingValue.empty, value);

  test('Spaces come in while typing; it stops at 11 digits', () {
    var shown = '';
    for (final d in '091712345678'.split('')) {
      shown = type(v('$shown$d')).text;
    }
    expect(shown, '0917 123 4567');
    expect(type(v('0917')).text, '0917');
    expect(type(v('09171')).text, '0917 1');
    expect(type(v('abc-09 17')).text, '0917');
  });

  test('Pasted +63 and 917 numbers become 0917', () {
    expect(type(v('+63 917 123 4567')).text, '0917 123 4567');
    expect(type(v('9171234567')).text, '0917 123 4567');
  });

  test('The cursor stays by its digit when editing the middle', () {
    // "0917 123" with 5 typed after 091.
    final e = type(v('09157 123', 4));
    expect(e.text, '0915 712 3');
    expect(e.selection.end, 4);
    // Backspace over the space keeps the number.
    final b = type(v('0917123', 4));
    expect(b.text, '0917 123');
    expect(b.selection.end, 4);
  });

  test('Only 09 numbers with 11 digits are valid', () {
    expect(PhMobile.isValid('0917 123 4567'), isTrue);
    expect(PhMobile.isValid('0917 123 456'), isFalse);
    expect(PhMobile.isValid('0817 123 4567'), isFalse);
    expect(PhMobile.show('09171234567'), '0917 123 4567');
    expect(PhMobile.show('02 8123 4567'), '02 8123 4567'); // left alone
    expect(PhMobile.show(null), '');
  });
}
