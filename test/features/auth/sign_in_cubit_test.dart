import 'package:flutter_test/flutter_test.dart';
import 'package:gem_mobile_booking_app/core/utils/auth_error_mapper.dart';
import 'package:gem_mobile_booking_app/core/utils/validators.dart';
import 'package:gem_mobile_booking_app/features/auth/domain/failures.dart';
import 'package:gem_mobile_booking_app/features/auth/presentation/cubit/sign_in_cubit.dart';

import 'fakes.dart';

void main() {
  late FakeAuthRepository repository;
  late SignInCubit cubit;

  setUp(() {
    repository = FakeAuthRepository();
    cubit = SignInCubit(repository: repository);
  });

  tearDown(() async {
    await cubit.close();
  });

  group('initial state', () {
    test('defaults to phone mode', () {
      expect(cubit.state.mode, SignInMode.phone);
      expect(cubit.state.isLoading, isFalse);
      expect(cubit.state.isSuccess, isFalse);
    });
  });

  group('toggleMode', () {
    test('switches to email mode and clears errors', () {
      cubit.toggleMode();
      expect(cubit.state.mode, SignInMode.email);
      cubit.toggleMode();
      expect(cubit.state.mode, SignInMode.phone);
    });

    test('is ignored while loading', () async {
      repository.signInPhoneError = AuthFailure(AuthErrorMapper.networkKey);
      final future = cubit.submitPhone(
        national: '01001234567',
        isoCode: 'EG',
        dialCode: '20',
        password: '12345678',
        preferredLanguage: 'en',
      );
      cubit.toggleMode();
      await future;
      expect(cubit.state.mode, SignInMode.phone);
    });
  });

  group('submitPhone', () {
    test('sets field errors for invalid input', () async {
      await cubit.submitPhone(
        national: '',
        isoCode: 'EG',
        dialCode: '20',
        password: 'short',
        preferredLanguage: 'en',
      );

      expect(cubit.state.identifierErrorKey, Validators.phoneRequiredKey);
      expect(cubit.state.passwordErrorKey, Validators.passwordTooShortKey);
      expect(repository.signInPhoneCalls, 0);
    });

    test('normalizes the phone to E.164 and signs in', () async {
      await cubit.submitPhone(
        national: '01001234567',
        isoCode: 'EG',
        dialCode: '20',
        password: '12345678',
        preferredLanguage: 'en',
      );

      expect(repository.signInPhoneCalls, 1);
      expect(repository.lastSignInPhone, '+201001234567');
      expect(cubit.state.isSuccess, isTrue);
      expect(cubit.state.errorKey, isNull);
    });

    test('converts Arabic-Indic digits before submitting', () async {
      await cubit.submitPhone(
        national: '٠١٠٠١٢٣٤٥٦٧',
        isoCode: 'EG',
        dialCode: '20',
        password: '12345678',
        preferredLanguage: 'en',
      );

      expect(repository.lastSignInPhone, '+201001234567');
    });

    test('surfaces repository failures as form errors', () async {
      repository.signInPhoneError = const AuthFailure(
        AuthErrorMapper.invalidCredentialsKey,
      );

      await cubit.submitPhone(
        national: '01001234567',
        isoCode: 'EG',
        dialCode: '20',
        password: '12345678',
        preferredLanguage: 'en',
      );

      expect(cubit.state.isSuccess, isFalse);
      expect(
        cubit.state.errorKey,
        AuthErrorMapper.invalidCredentialsKey,
      );
    });

    test('blocks duplicate submissions while loading', () async {
      repository.signInPhoneError = AuthFailure(AuthErrorMapper.networkKey);
      final first = cubit.submitPhone(
        national: '01001234567',
        isoCode: 'EG',
        dialCode: '20',
        password: '12345678',
        preferredLanguage: 'en',
      );
      await cubit.submitPhone(
        national: '01001234567',
        isoCode: 'EG',
        dialCode: '20',
        password: '12345678',
        preferredLanguage: 'en',
      );
      await first;

      expect(repository.signInPhoneCalls, 1);
    });
  });

  group('submitEmail', () {
    test('validates and lowercases the email', () async {
      await cubit.submitEmail(
        email: '  User@Example.COM ',
        password: '12345678',
        preferredLanguage: 'en',
      );

      expect(repository.lastSignInEmail, 'user@example.com');
      expect(cubit.state.isSuccess, isTrue);
    });

    test('rejects an invalid email', () async {
      await cubit.submitEmail(
        email: 'not-an-email',
        password: '12345678',
        preferredLanguage: 'en',
      );

      expect(cubit.state.identifierErrorKey, Validators.emailInvalidKey);
      expect(repository.signInEmailCalls, 0);
    });
  });

  group('signInWithGoogle', () {
    test('treats cancellation as a silent no-op', () async {
      repository.googleError = const AuthCancelledException();

      await cubit.signInWithGoogle(preferredLanguage: 'en');

      expect(cubit.state.isSuccess, isFalse);
      expect(cubit.state.errorKey, isNull);
      expect(cubit.state.isLoading, isFalse);
    });

    test('maps account-exists errors', () async {
      repository.googleError = const AuthFailure(
        AuthErrorMapper.accountExistsWithDifferentCredentialKey,
      );

      await cubit.signInWithGoogle(preferredLanguage: 'en');

      expect(
        cubit.state.errorKey,
        AuthErrorMapper.accountExistsWithDifferentCredentialKey,
      );
    });
  });
}
