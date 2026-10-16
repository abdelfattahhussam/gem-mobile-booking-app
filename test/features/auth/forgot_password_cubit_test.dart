import 'package:flutter_test/flutter_test.dart';
import 'package:gem_mobile_booking_app/core/theme/app_dimens.dart';
import 'package:gem_mobile_booking_app/core/utils/auth_error_mapper.dart';
import 'package:gem_mobile_booking_app/core/utils/validators.dart';
import 'package:gem_mobile_booking_app/features/auth/domain/failures.dart';
import 'package:gem_mobile_booking_app/features/auth/presentation/cubit/forgot_password_cubit.dart';

import 'fakes.dart';

void main() {
  late FakeAuthRepository repository;
  late ForgotPasswordCubit cubit;

  setUp(() {
    repository = FakeAuthRepository();
    cubit = ForgotPasswordCubit(repository: repository);
  });

  tearDown(() async {
    await cubit.close();
  });

  test('rejects an invalid email', () async {
    await cubit.submit('not-an-email');
    expect(cubit.state.emailErrorKey, Validators.emailInvalidKey);
    expect(repository.resetCalls, 0);
  });

  test('sends the reset link and starts the cooldown', () async {
    await cubit.submit('User@Example.com');

    expect(repository.resetCalls, 1);
    expect(cubit.state.isEmailSent, isTrue);
    expect(cubit.state.sentEmail, 'user@example.com');
    expect(cubit.state.resendCooldown, AppDimens.resendCooldownSeconds);
    expect(cubit.state.canResend, isFalse);
  });

  test('resend is blocked during the cooldown', () async {
    await cubit.submit('user@example.com');
    await cubit.resend();
    expect(repository.resetCalls, 1);
  });

  test('maps repository failures', () async {
    repository.resetError = const AuthFailure(AuthErrorMapper.networkKey);
    await cubit.submit('user@example.com');
    expect(cubit.state.isEmailSent, isFalse);
    expect(cubit.state.errorKey, AuthErrorMapper.networkKey);
  });
}
