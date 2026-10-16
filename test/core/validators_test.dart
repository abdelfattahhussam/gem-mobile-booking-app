import 'package:flutter_test/flutter_test.dart';
import 'package:gem_mobile_booking_app/core/utils/validators.dart';

void main() {
  group('Validators.name', () {
    test('rejects empty name', () {
      expect(Validators.name('   '), Validators.nameRequiredKey);
    });

    test('rejects a single character', () {
      expect(Validators.name('A'), Validators.nameTooShortKey);
    });

    test('accepts a valid name', () {
      expect(Validators.name('Hanna Schleifer'), isNull);
    });
  });

  group('Validators.email', () {
    test('rejects empty email', () {
      expect(Validators.email(''), Validators.emailRequiredKey);
    });

    test('rejects invalid email', () {
      expect(Validators.email('not-an-email'), Validators.emailInvalidKey);
    });

    test('accepts valid email and trims', () {
      expect(Validators.email('  user@example.com '), isNull);
    });
  });

  group('Validators.phone', () {
    test('rejects empty phone', () {
      expect(
        Validators.phone(national: '', isoCode: 'EG', dialCode: '20'),
        Validators.phoneRequiredKey,
      );
    });

    test('rejects invalid Egyptian number', () {
      expect(
        Validators.phone(national: '12345', isoCode: 'EG', dialCode: '20'),
        Validators.phoneInvalidKey,
      );
    });

    test('accepts valid Egyptian number', () {
      expect(
        Validators.phone(
          national: '01001234567',
          isoCode: 'EG',
          dialCode: '20',
        ),
        isNull,
      );
    });

    test('accepts Egyptian number 01011108368 and 1011108368', () {
      expect(
        Validators.phone(
          national: '01011108368',
          isoCode: 'EG',
          dialCode: '20',
        ),
        isNull,
      );
      expect(
        Validators.phone(
          national: '1011108368',
          isoCode: 'EG',
          dialCode: '20',
        ),
        isNull,
      );
    });
  });

  group('Validators.password', () {
    test('rejects empty password', () {
      expect(Validators.password(''), Validators.passwordRequiredKey);
    });

    test('rejects password shorter than 8 characters', () {
      expect(Validators.password('short1'), Validators.passwordTooShortKey);
    });

    test('accepts password with 8 or more characters', () {
      expect(Validators.password('12345678'), isNull);
    });
  });

  group('Validators.confirmPassword', () {
    test('rejects empty confirmation', () {
      expect(
        Validators.confirmPassword('', '12345678'),
        Validators.confirmPasswordRequiredKey,
      );
    });

    test('rejects mismatched confirmation', () {
      expect(
        Validators.confirmPassword('abcdefgh', '12345678'),
        Validators.passwordMismatchKey,
      );
    });

    test('accepts matching confirmation', () {
      expect(Validators.confirmPassword('12345678', '12345678'), isNull);
    });
  });
}
