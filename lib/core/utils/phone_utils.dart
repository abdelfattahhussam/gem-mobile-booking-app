import 'package:phone_numbers_parser/phone_numbers_parser.dart';

import 'english_digits_formatter.dart';

/// Pure-Dart phone helpers shared by fields, validators and repositories.
abstract final class PhoneUtils {
  /// Converts a national number and dial code into an E.164 string.
  ///
  /// * Strips spaces, hyphens, parentheses and any non-digit characters.
  /// * Converts Arabic-Indic and Persian digits to ASCII.
  /// * Removes a single leading national trunk `0` when present.
  /// * Prepends the selected country dial code.
  static String toE164({required String dialCode, required String national}) {
    final digits = EnglishDigitsFormatter.digitsOnly(national);
    final nationalDigits = stripNationalTrunkPrefix(digits);
    final dialDigits = EnglishDigitsFormatter.digitsOnly(dialCode);
    return '+$dialDigits$nationalDigits';
  }

  /// Removes a single leading national trunk `0` from a digit string.
  static String stripNationalTrunkPrefix(String digits) {
    if (digits.length > 1 && digits.startsWith('0')) {
      return digits.substring(1);
    }
    return digits;
  }

  /// Normalizes the field content to ASCII digits only.
  static String normalizeNational(String input) =>
      EnglishDigitsFormatter.digitsOnly(input);

  /// Placeholder shown inside the phone field, e.g. `+20 000 000 0000`.
  static String hintFor(String dialCode) =>
      '+${EnglishDigitsFormatter.digitsOnly(dialCode)} 000 000 0000';

  /// Whether the entered national number is valid for [isoCode].
  ///
  /// Uses `phone_numbers_parser` pattern validation for the selected country.
  static bool isValid({
    required String isoCode,
    required String dialCode,
    required String national,
  }) {
    final digits = EnglishDigitsFormatter.digitsOnly(national);
    if (digits.isEmpty) {
      return false;
    }
    try {
      final parser = PhoneParser();
      final subscriberDigits = stripNationalTrunkPrefix(digits);
      final phone = parser.parseNational(isoCode, subscriberDigits);
      return parser.validate(phone);
    } on PhoneNumberException {
      return false;
    } catch (_) {
      return false;
    }
  }
}
