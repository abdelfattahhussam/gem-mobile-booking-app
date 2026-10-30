import 'package:flutter_test/flutter_test.dart';
import 'package:gem_mobile_booking_app/core/utils/auth_error_mapper.dart';
import 'package:gem_mobile_booking_app/core/utils/validators.dart';
import 'package:gem_mobile_booking_app/features/auth/domain/failures.dart';
import 'package:gem_mobile_booking_app/features/auth/presentation/cubit/sign_up_cubit.dart';

import 'fakes.dart';

void main() {
  late FakeAuthRepository repository;
  late SignUpCubit cubit;

  setUp(() {
    repository = FakeAuthRepository();
    cubit = SignUpCubit(repository: repository);
  });

  tearDown(() async {
    await cubit.close();
  });

  Future<void> submitValid() {
    return cubit.submit(
      name: 'Hanna Schleifer',
      email: 'hanna@example.com',
      national: '01001234567',
      isoCode: 'EG',
      dialCode: '20',
      password: '12345678',
      confirmPassword: '12345678',
      preferredLanguage: 'en',
      nationality: 'EG',
      dateOfBirth: '2000-05-15',
    );
  }

  test('validates all fields on first submit', () async {
    await cubit.submit(
      name: '',
      email: 'bad',
      national: '',
      isoCode: 'EG',
      dialCode: '20',
      password: '123',
      confirmPassword: '124',
      preferredLanguage: 'en',
    );

    expect(cubit.state.nameErrorKey, Validators.nameRequiredKey);
    expect(cubit.state.emailErrorKey, Validators.emailInvalidKey);
    expect(cubit.state.phoneErrorKey, Validators.phoneRequiredKey);
    expect(cubit.state.passwordErrorKey, Validators.passwordTooShortKey);
    expect(cubit.state.confirmPasswordErrorKey, Validators.passwordMismatchKey);
    expect(repository.signUpCalls, 0);
  });

  test('rejects mismatched confirmation', () async {
    await cubit.submit(
      name: 'Hanna Schleifer',
      email: 'hanna@example.com',
      national: '01001234567',
      isoCode: 'EG',
      dialCode: '20',
      password: '12345678',
      confirmPassword: '87654321',
      preferredLanguage: 'en',
    );

    expect(
      cubit.state.confirmPasswordErrorKey,
      Validators.passwordMismatchKey,
    );
    expect(repository.signUpCalls, 0);
  });

  test('signs up with normalized values on success', () async {
    await submitValid();

    expect(repository.signUpCalls, 1);
    expect(repository.lastSignUpName, 'Hanna Schleifer');
    expect(repository.lastSignUpEmail, 'hanna@example.com');
    expect(repository.lastSignUpPhone, '+201001234567');
    expect(cubit.state.isSuccess, isTrue);
  });

  test('shows phone_taken as a form error', () async {
    repository.signUpError = const AuthFailure(AuthErrorMapper.phoneTakenKey);

    await submitValid();

    expect(cubit.state.isSuccess, isFalse);
    expect(cubit.state.errorKey, AuthErrorMapper.phoneTakenKey);
  });

  test('shows the cleanup message when rollback fails', () async {
    repository.signUpError = const AuthFailure(
      AuthErrorMapper.profileFailedKey,
      rollbackFailed: true,
    );

    await submitValid();

    expect(cubit.state.errorKey, AuthErrorMapper.signUpCleanupFailedKey);
  });

  test('google cancellation is silent', () async {
    repository.googleError = const AuthCancelledException();
    await cubit.submitGoogle(preferredLanguage: 'en');
    expect(cubit.state.errorKey, isNull);
    expect(cubit.state.isSuccess, isFalse);
  });
}
