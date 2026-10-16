import 'package:flutter_test/flutter_test.dart';
import 'package:gem_mobile_booking_app/core/utils/english_digits_formatter.dart';

void main() {
  group('EnglishDigitsFormatter.normalizeDigits', () {
    test('converts Arabic-Indic digits to ASCII', () {
      expect(
        EnglishDigitsFormatter.normalizeDigits('٠١٢٣٤٥٦٧٨٩'),
        '0123456789',
      );
    });

    test('converts Persian digits to ASCII', () {
      expect(
        EnglishDigitsFormatter.normalizeDigits('۰۱۲۳۴۵۶۷۸۹'),
        '0123456789',
      );
    });

    test('keeps non-digit characters unchanged', () {
      expect(EnglishDigitsFormatter.normalizeDigits('+20 ١٢٣'), '+20 123');
    });
  });

  group('EnglishDigitsFormatter.digitsOnly', () {
    test('strips non-digit characters after normalizing', () {
      expect(
        EnglishDigitsFormatter.digitsOnly('+20 (010) ١٢٣-۴۵'),
        '2001012345',
      );
    });

    test('returns empty string for no digits', () {
      expect(EnglishDigitsFormatter.digitsOnly('abc + -'), '');
    });
  });

  group('EnglishDigitsFormatter as TextInputFormatter', () {
    test('replaces Arabic-Indic digits while typing', () {
      const formatter = EnglishDigitsFormatter();
      final result = formatter.formatEditUpdate(
        const TextEditingValue(text: ''),
        const TextEditingValue(text: '٠١٢'),
      );
      expect(result.text, '012');
    });

    test('removes pasted non-digit characters', () {
      const formatter = EnglishDigitsFormatter();
      final result = formatter.formatEditUpdate(
        const TextEditingValue(text: ''),
        const TextEditingValue(text: '01a2b3'),
      );
      expect(result.text, '0123');
    });

    test('keeps valid digit input unchanged', () {
      const formatter = EnglishDigitsFormatter();
      const value = TextEditingValue(text: '01001234567');
      final result = formatter.formatEditUpdate(const TextEditingValue(), value);
      expect(result.text, '01001234567');
      expect(result.selection, value.selection);
    });
  });
}
