import 'package:flutter_test/flutter_test.dart';
import 'package:gem_mobile_booking_app/core/utils/phone_utils.dart';

void main() {
  group('PhoneUtils.toE164', () {
    test('combines dial code and national number', () {
      expect(
        PhoneUtils.toE164(dialCode: '20', national: '1001234567'),
        '+201001234567',
      );
    });

    test('strips a leading national trunk zero', () {
      expect(
        PhoneUtils.toE164(dialCode: '20', national: '01001234567'),
        '+201001234567',
      );
    });

    test('normalizes 01011108368 and 1011108368 to +201011108368', () {
      expect(
        PhoneUtils.toE164(dialCode: '20', national: '01011108368'),
        '+201011108368',
      );
      expect(
        PhoneUtils.toE164(dialCode: '20', national: '1011108368'),
        '+201011108368',
      );
    });

    test('strips spaces and hyphens', () {
      expect(
        PhoneUtils.toE164(dialCode: '20', national: '0100 123-4567'),
        '+201001234567',
      );
    });

    test('converts Arabic-Indic digits', () {
      expect(
        PhoneUtils.toE164(dialCode: '20', national: '٠١٠٠١٢٣٤٥٦٧'),
        '+201001234567',
      );
    });

    test('converts Persian digits', () {
      expect(
        PhoneUtils.toE164(dialCode: '20', national: '۰۱۰۰۱۲۳۴۵۶۷'),
        '+201001234567',
      );
    });

    test('keeps numbers without a leading zero', () {
      expect(
        PhoneUtils.toE164(dialCode: '1', national: '2025550123'),
        '+12025550123',
      );
    });
  });

  group('PhoneUtils.isValid', () {
    test('accepts a valid Egyptian mobile number', () {
      expect(
        PhoneUtils.isValid(
          isoCode: 'EG',
          dialCode: '20',
          national: '01001234567',
        ),
        isTrue,
      );
    });

    test('accepts Egyptian mobile number 01011108368 with trunk zero', () {
      expect(
        PhoneUtils.isValid(
          isoCode: 'EG',
          dialCode: '20',
          national: '01011108368',
        ),
        isTrue,
      );
    });

    test('accepts Egyptian mobile number 1011108368 without trunk zero', () {
      expect(
        PhoneUtils.isValid(
          isoCode: 'EG',
          dialCode: '20',
          national: '1011108368',
        ),
        isTrue,
      );
    });

    test('accepts Egyptian mobile number in Arabic-Indic digits', () {
      expect(
        PhoneUtils.isValid(
          isoCode: 'EG',
          dialCode: '20',
          national: '٠١٠١١١٠٨٣٦٨',
        ),
        isTrue,
      );
    });

    test('rejects an empty number', () {
      expect(
        PhoneUtils.isValid(isoCode: 'EG', dialCode: '20', national: ''),
        isFalse,
      );
    });

    test('rejects a number that is too short', () {
      expect(
        PhoneUtils.isValid(isoCode: 'EG', dialCode: '20', national: '0100'),
        isFalse,
      );
    });

    test('rejects a number that is too long', () {
      expect(
        PhoneUtils.isValid(
          isoCode: 'EG',
          dialCode: '20',
          national: '010012345678901',
        ),
        isFalse,
      );
    });
  });

  group('PhoneUtils.hintFor', () {
    test('renders the expected hint pattern', () {
      expect(PhoneUtils.hintFor('20'), '+20 000 000 0000');
    });
  });
}
