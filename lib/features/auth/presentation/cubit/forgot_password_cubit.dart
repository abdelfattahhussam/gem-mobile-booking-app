import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_dimens.dart';
import '../../../../core/utils/auth_error_mapper.dart';
import '../../../../core/utils/validators.dart';
import '../../domain/auth_repository.dart';
import '../../domain/failures.dart';

class ForgotPasswordState extends Equatable {
  const ForgotPasswordState({
    this.isLoading = false,
    this.isEmailSent = false,
    this.sentEmail,
    this.errorKey,
    this.emailErrorKey,
    this.resendCooldown = 0,
  });

  final bool isLoading;
  final bool isEmailSent;
  final String? sentEmail;
  final String? errorKey;
  final String? emailErrorKey;
  final int resendCooldown;

  bool get canResend => !isLoading && resendCooldown == 0;

  ForgotPasswordState copyWith({
    bool? isLoading,
    bool? isEmailSent,
    String? sentEmail,
    String? errorKey,
    String? emailErrorKey,
    int? resendCooldown,
    bool clearError = false,
    bool clearEmailError = false,
  }) {
    return ForgotPasswordState(
      isLoading: isLoading ?? this.isLoading,
      isEmailSent: isEmailSent ?? this.isEmailSent,
      sentEmail: sentEmail ?? this.sentEmail,
      errorKey: clearError ? null : (errorKey ?? this.errorKey),
      emailErrorKey:
          clearEmailError ? null : (emailErrorKey ?? this.emailErrorKey),
      resendCooldown: resendCooldown ?? this.resendCooldown,
    );
  }

  @override
  List<Object?> get props => [
        isLoading,
        isEmailSent,
        sentEmail,
        errorKey,
        emailErrorKey,
        resendCooldown,
      ];
}

class ForgotPasswordCubit extends Cubit<ForgotPasswordState> {
  ForgotPasswordCubit({required this.repository})
      : super(const ForgotPasswordState());

  final AuthRepository repository;
  Timer? _cooldownTimer;

  Future<void> submit(String email) async {
    if (state.isLoading) return;

    final emailError = Validators.email(email);
    if (emailError != null) {
      emit(state.copyWith(emailErrorKey: emailError, clearError: true));
      return;
    }

    await _send(email.trim().toLowerCase());
  }

  Future<void> resend() async {
    if (!state.canResend) return;
    final email = state.sentEmail;
    if (email == null) return;
    await _send(email);
  }

  Future<void> _send(String email) async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      await repository.sendPasswordResetEmail(email);
      if (isClosed) return;
      emit(
        state.copyWith(
          isLoading: false,
          isEmailSent: true,
          sentEmail: email,
          resendCooldown: AppDimens.resendCooldownSeconds,
        ),
      );
      _startCooldown();
    } on AuthFailure catch (failure) {
      if (isClosed) return;
      emit(state.copyWith(isLoading: false, errorKey: failure.messageKey));
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(isLoading: false, errorKey: AuthErrorMapper.unknownKey),
      );
    }
  }

  void _startCooldown() {
    _cooldownTimer?.cancel();
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (isClosed) {
        timer.cancel();
        return;
      }
      final next = state.resendCooldown - 1;
      if (next <= 0) {
        timer.cancel();
        emit(state.copyWith(resendCooldown: 0));
      } else {
        emit(state.copyWith(resendCooldown: next));
      }
    });
  }

  @override
  Future<void> close() {
    _cooldownTimer?.cancel();
    return super.close();
  }
}
