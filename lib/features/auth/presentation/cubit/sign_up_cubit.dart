import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/auth_error_mapper.dart';
import '../../../../core/utils/phone_utils.dart';
import '../../../../core/utils/validators.dart';
import '../../domain/auth_repository.dart';
import '../../domain/failures.dart';

class SignUpState extends Equatable {
  const SignUpState({
    this.isLoading = false,
    this.isSuccess = false,
    this.errorKey,
    this.nameErrorKey,
    this.emailErrorKey,
    this.phoneErrorKey,
    this.nationalityErrorKey,
    this.dateOfBirthErrorKey,
    this.passwordErrorKey,
    this.confirmPasswordErrorKey,
  });

  final bool isLoading;
  final bool isSuccess;

  /// Form-level error key.
  final String? errorKey;
  final String? nameErrorKey;
  final String? emailErrorKey;
  final String? phoneErrorKey;
  final String? nationalityErrorKey;
  final String? dateOfBirthErrorKey;
  final String? passwordErrorKey;
  final String? confirmPasswordErrorKey;

  bool get canSubmit => !isLoading;

  SignUpState copyWith({
    bool? isLoading,
    bool? isSuccess,
    String? errorKey,
    String? nameErrorKey,
    String? emailErrorKey,
    String? phoneErrorKey,
    String? nationalityErrorKey,
    String? dateOfBirthErrorKey,
    String? passwordErrorKey,
    String? confirmPasswordErrorKey,
    bool clearError = false,
    bool clearNameError = false,
    bool clearEmailError = false,
    bool clearPhoneError = false,
    bool clearNationalityError = false,
    bool clearDateOfBirthError = false,
    bool clearPasswordError = false,
    bool clearConfirmPasswordError = false,
  }) {
    return SignUpState(
      isLoading: isLoading ?? this.isLoading,
      isSuccess: isSuccess ?? this.isSuccess,
      errorKey: clearError ? null : (errorKey ?? this.errorKey),
      nameErrorKey: clearNameError ? null : (nameErrorKey ?? this.nameErrorKey),
      emailErrorKey:
          clearEmailError ? null : (emailErrorKey ?? this.emailErrorKey),
      phoneErrorKey:
          clearPhoneError ? null : (phoneErrorKey ?? this.phoneErrorKey),
      nationalityErrorKey: clearNationalityError
          ? null
          : (nationalityErrorKey ?? this.nationalityErrorKey),
      dateOfBirthErrorKey: clearDateOfBirthError
          ? null
          : (dateOfBirthErrorKey ?? this.dateOfBirthErrorKey),
      passwordErrorKey: clearPasswordError
          ? null
          : (passwordErrorKey ?? this.passwordErrorKey),
      confirmPasswordErrorKey: clearConfirmPasswordError
          ? null
          : (confirmPasswordErrorKey ?? this.confirmPasswordErrorKey),
    );
  }

  @override
  List<Object?> get props => [
        isLoading,
        isSuccess,
        errorKey,
        nameErrorKey,
        emailErrorKey,
        phoneErrorKey,
        nationalityErrorKey,
        dateOfBirthErrorKey,
        passwordErrorKey,
        confirmPasswordErrorKey,
      ];
}

class SignUpCubit extends Cubit<SignUpState> {
  SignUpCubit({required this.repository}) : super(const SignUpState());

  final AuthRepository repository;

  Future<void> submit({
    required String name,
    required String email,
    required String national,
    required String isoCode,
    required String dialCode,
    String? nationality,
    String? dateOfBirth,
    required String password,
    required String confirmPassword,
    required String preferredLanguage,
  }) async {
    if (state.isLoading) return;

    final nameError = Validators.name(name);
    final emailError = Validators.email(email);
    final phoneError = Validators.phone(
      national: national,
      isoCode: isoCode,
      dialCode: dialCode,
    );
    // Nationality and date of birth are required at registration; they are
    // pickers so the error keys distinguish "not chosen yet".
    final nationalityError = nationality == null || nationality.isEmpty
        ? Validators.errorNationalityRequired
        : null;
    final dateOfBirthError = dateOfBirth == null || dateOfBirth.isEmpty
        ? Validators.errorDateOfBirthRequired
        : null;
    final passwordError = Validators.password(password);
    final confirmError = Validators.confirmPassword(confirmPassword, password);

    if (nameError != null ||
        emailError != null ||
        phoneError != null ||
        nationalityError != null ||
        dateOfBirthError != null ||
        passwordError != null ||
        confirmError != null) {
      emit(
        state.copyWith(
          nameErrorKey: nameError,
          emailErrorKey: emailError,
          phoneErrorKey: phoneError,
          nationalityErrorKey: nationalityError,
          dateOfBirthErrorKey: dateOfBirthError,
          passwordErrorKey: passwordError,
          confirmPasswordErrorKey: confirmError,
          clearError: true,
        ),
      );
      return;
    }

    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      await repository.signUpWithEmail(
        name: name.trim(),
        email: email.trim().toLowerCase(),
        phoneE164: PhoneUtils.toE164(dialCode: dialCode, national: national),
        password: password,
        preferredLanguage: preferredLanguage,
        nationality: nationality!,
        dateOfBirth: dateOfBirth!,
      );
      if (isClosed) return;
      emit(
        state.copyWith(
          isLoading: false,
          isSuccess: true,
          clearNationalityError: true,
          clearDateOfBirthError: true,
        ),
      );
    } on AuthFailure catch (failure) {
      if (isClosed) return;
      emit(
        state.copyWith(
          isLoading: false,
          errorKey: failure.rollbackFailed
              ? AuthErrorMapper.signUpCleanupFailedKey
              : failure.messageKey,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(isLoading: false, errorKey: AuthErrorMapper.unknownKey),
      );
    }
  }

  Future<void> submitGoogle({required String preferredLanguage}) async {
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
      emit(state.copyWith(isLoading: false, errorKey: failure.messageKey));
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(isLoading: false, errorKey: AuthErrorMapper.unknownKey),
      );
    }
  }
}
