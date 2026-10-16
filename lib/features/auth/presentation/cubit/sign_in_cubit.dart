import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/auth_error_mapper.dart';
import '../../../../core/utils/phone_utils.dart';
import '../../../../core/utils/validators.dart';
import '../../domain/auth_repository.dart';
import '../../domain/failures.dart';

enum SignInMode { phone, email }

class SignInState extends Equatable {
  const SignInState({
    this.mode = SignInMode.phone,
    this.isLoading = false,
    this.isSuccess = false,
    this.errorKey,
    this.identifierErrorKey,
    this.passwordErrorKey,
  });

  final SignInMode mode;
  final bool isLoading;
  final bool isSuccess;

  /// Form-level error key.
  final String? errorKey;
  final String? identifierErrorKey;
  final String? passwordErrorKey;

  bool get canSubmit => !isLoading;

  SignInState copyWith({
    SignInMode? mode,
    bool? isLoading,
    bool? isSuccess,
    String? errorKey,
    String? identifierErrorKey,
    String? passwordErrorKey,
    bool clearError = false,
    bool clearIdentifierError = false,
    bool clearPasswordError = false,
  }) {
    return SignInState(
      mode: mode ?? this.mode,
      isLoading: isLoading ?? this.isLoading,
      isSuccess: isSuccess ?? this.isSuccess,
      errorKey: clearError ? null : (errorKey ?? this.errorKey),
      identifierErrorKey: clearIdentifierError
          ? null
          : (identifierErrorKey ?? this.identifierErrorKey),
      passwordErrorKey: clearPasswordError
          ? null
          : (passwordErrorKey ?? this.passwordErrorKey),
    );
  }

  @override
  List<Object?> get props => [
        mode,
        isLoading,
        isSuccess,
        errorKey,
        identifierErrorKey,
        passwordErrorKey,
      ];
}

class SignInCubit extends Cubit<SignInState> {
  SignInCubit({required this.repository}) : super(const SignInState());

  final AuthRepository repository;

  /// Switches between phone and email identifier modes.
  ///
  /// Clears the identifier error and keeps the password intact. The screen
  /// clears the identifier field when the mode changes.
  void toggleMode() {
    if (state.isLoading) return;
    final nextMode = state.mode == SignInMode.phone
        ? SignInMode.email
        : SignInMode.phone;
    emit(
      state.copyWith(
        mode: nextMode,
        clearError: true,
        clearIdentifierError: true,
        clearPasswordError: true,
      ),
    );
  }

  Future<void> submitPhone({
    required String national,
    required String isoCode,
    required String dialCode,
    required String password,
    required String preferredLanguage,
  }) async {
    final phoneError = Validators.phone(
      national: national,
      isoCode: isoCode,
      dialCode: dialCode,
    );
    final passwordError = Validators.password(password);

    if (phoneError != null || passwordError != null) {
      emit(
        state.copyWith(
          identifierErrorKey: phoneError,
          passwordErrorKey: passwordError,
          clearError: true,
        ),
      );
      return;
    }

    await _authenticate(
      () => repository.signInWithPhone(
        phoneE164: PhoneUtils.toE164(dialCode: dialCode, national: national),
        password: password,
        preferredLanguage: preferredLanguage,
      ),
    );
  }

  Future<void> submitEmail({
    required String email,
    required String password,
    required String preferredLanguage,
  }) async {
    final emailError = Validators.email(email);
    final passwordError = Validators.password(password);

    if (emailError != null || passwordError != null) {
      emit(
        state.copyWith(
          identifierErrorKey: emailError,
          passwordErrorKey: passwordError,
          clearError: true,
        ),
      );
      return;
    }

    await _authenticate(
      () => repository.signInWithEmail(
        email: email.trim().toLowerCase(),
        password: password,
        preferredLanguage: preferredLanguage,
      ),
    );
  }

  Future<void> signInWithGoogle({required String preferredLanguage}) async {
    if (state.isLoading) return;
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      await repository.signInWithGoogle(
        preferredLanguage: preferredLanguage,
      );
      if (isClosed) return;
      emit(state.copyWith(isLoading: false, isSuccess: true));
    } on AuthCancelledException {
      if (isClosed) return;
      emit(state.copyWith(isLoading: false));
    } on AuthFailure catch (failure) {
      if (isClosed) return;
      emit(
        state.copyWith(isLoading: false, errorKey: failure.messageKey),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(isLoading: false, errorKey: AuthErrorMapper.unknownKey),
      );
    }
  }

  Future<void> _authenticate(Future<void> Function() action) async {
    if (state.isLoading) return;
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      await action();
      if (isClosed) return;
      emit(state.copyWith(isLoading: false, isSuccess: true));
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
}
