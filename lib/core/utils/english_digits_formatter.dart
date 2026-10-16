import 'package:flutter/services.dart';

/// Converts Arabic-Indic and Persian digits to ASCII and keeps digits only.
///
/// A phone number must never retain Arabic-Indic or Persian digits, even when
/// the user types with an Arabic keyboard that ignores the keyboard type hint.
class EnglishDigitsFormatter extends TextInputFormatter {
  const EnglishDigitsFormatter();

  static const Map<String, String> _arabicIndic = {
    '٠': '0',
    '١': '1',
    '٢': '2',
    '٣': '3',
    '٤': '4',
    '٥': '5',
    '٦': '6',
    '٧': '7',
    '٨': '8',
    '٩': '9',
  };

  static const Map<String, String> _persian = {
    '۰': '0',
    '۱': '1',
    '۲': '2',
    '۳': '3',
    '۴': '4',
    '۵': '5',
    '۶': '6',
    '۷': '7',
    '۸': '8',
    '۹': '9',
  };

  /// Converts any Arabic-Indic or Persian digits in [input] to ASCII digits.
  static String normalizeDigits(String input) {
    final buffer = StringBuffer();
    for (final rune in input.runes) {
      final char = String.fromCharCode(rune);
      buffer.write(_arabicIndic[char] ?? _persian[char] ?? char);
    }
    return buffer.toString();
  }

  /// Normalizes digits and keeps only ASCII digit characters.
  static String digitsOnly(String input) {
    final normalized = normalizeDigits(input);
    final buffer = StringBuffer();
    for (final char in normalized.split('')) {
      final code = char.codeUnitAt(0);
      if (code >= 0x30 && code <= 0x39) {
        buffer.write(char);
      }
    }
    return buffer.toString();
  }

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final filtered = digitsOnly(newValue.text);
    if (filtered == newValue.text) {
      return newValue;
    }
    final end = newValue.selection.end;
    if (end < 0) {
      return TextEditingValue(
        text: filtered,
        selection: TextSelection.collapsed(offset: filtered.length),
      );
    }
    final removed = (newValue.text.length - filtered.length).clamp(0, end);
    return TextEditingValue(
      text: filtered,
      selection: TextSelection.collapsed(offset: (end - removed).clamp(0, filtered.length)),
    );
  }
}
