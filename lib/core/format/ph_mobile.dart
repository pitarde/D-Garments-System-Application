import 'dart:math' as math;

import 'package:flutter/services.dart';

/// Philippine mobile numbers (mobile and GCash boxes – Ken, 2026-12-23):
/// 11 digits, shown and saved as "0917 123 4567".
abstract final class PhMobile {
  static final _valid = RegExp(r'^09\d{2} \d{3} \d{4}$');

  static bool isValid(String text) => _valid.hasMatch(text);

  /// The digits as a local number: "+63 917…" and "917…" become "0917…",
  /// never more than 11.
  static String digits(String text) {
    var d = text.replaceAll(RegExp(r'\D'), '');
    if (d.startsWith('63')) d = '0${d.substring(2)}';
    if (d.startsWith('9')) d = '0$d';
    return d.length > 11 ? d.substring(0, 11) : d;
  }

  static String _spaced(String d) => [
    d.substring(0, math.min(4, d.length)),
    if (d.length > 4) d.substring(4, math.min(7, d.length)),
    if (d.length > 7) d.substring(7),
  ].join(' ');

  /// A saved number for showing: spaced when it is a real PH mobile number,
  /// else exactly as it was saved.
  static String show(String? saved) {
    final text = saved?.trim() ?? '';
    final spaced = _spaced(digits(text));
    final count = text.replaceAll(RegExp(r'\D'), '').length;
    return isValid(spaced) && count <= 12 ? spaced : text;
  }
}

/// Puts the spaces in while typing and stops at 11 digits.
class PhMobileFormatter extends TextInputFormatter {
  const PhMobileFormatter();

  static int _digitsIn(String s) => s.replaceAll(RegExp(r'\D'), '').length;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final raw = newValue.text;
    final digits = PhMobile.digits(raw);
    final text = PhMobile._spaced(digits);
    // Keep the cursor after the same digit (counted from the end when the
    // start of the number changed, e.g. 917 -> 0917).
    final end = newValue.selection.end < 0
        ? raw.length
        : newValue.selection.end;
    final after = _digitsIn(raw.substring(end));
    final before = after == 0
        ? digits.length
        : (digits.length - after).clamp(0, digits.length);
    var at = 0, seen = 0;
    while (at < text.length && seen < before) {
      if (text[at] != ' ') seen++;
      at++;
    }
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: at),
    );
  }
}
