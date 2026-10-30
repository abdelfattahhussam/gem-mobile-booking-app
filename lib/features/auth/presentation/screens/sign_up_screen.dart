import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/gem_countries.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/app_text_link.dart';
import '../../../../core/widgets/password_field.dart';
import '../../../../core/widgets/phone_field.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../auth_messages.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/sign_up_cubit.dart';
import '../widgets/auth_error_banner.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/auth_switch_prompt.dart';
import '../widgets/auth_title.dart';
import '../widgets/dob_picker_field.dart';
import '../widgets/google_auth_button.dart';
import '../widgets/nationality_picker_field.dart';
import '../widgets/or_divider.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _nationalPhoneController =
      TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  final FocusNode _nameFocus = FocusNode();
  final FocusNode _emailFocus = FocusNode();
  final FocusNode _phoneFocus = FocusNode();
  final FocusNode _passwordFocus = FocusNode();
  final FocusNode _confirmPasswordFocus = FocusNode();

  String _isoCode = 'EG';
  String _dialCode = '20';
  String? _nationalityIso;
  String? _dateOfBirth;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _nationalPhoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _nameFocus.dispose();
    _emailFocus.dispose();
    _phoneFocus.dispose();
    _passwordFocus.dispose();
    _confirmPasswordFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final cubit = context.read<SignUpCubit>();
    final preferredLanguage = Localizations.localeOf(context).languageCode;

    await cubit.submit(
      name: _nameController.text,
      email: _emailController.text,
      national: _nationalPhoneController.text,
      isoCode: _isoCode,
      dialCode: _dialCode,
      nationality: _nationalityIso == null
          ? null
          : countryFromIso(_nationalityIso!)?.nameEn,
      dateOfBirth: _dateOfBirth,
      password: _passwordController.text,
      confirmPassword: _confirmPasswordController.text,
      preferredLanguage: preferredLanguage,
    );

    if (!mounted) return;
    final state = cubit.state;
    if (state.isSuccess) {
      return;
    }
    _focusFirstInvalid(state);
  }

  void _focusFirstInvalid(SignUpState state) {
    if (state.nameErrorKey != null) {
      _nameFocus.requestFocus();
    } else if (state.emailErrorKey != null) {
      _emailFocus.requestFocus();
    } else if (state.phoneErrorKey != null) {
      _phoneFocus.requestFocus();
    } else if (state.nationalityErrorKey != null ||
        state.dateOfBirthErrorKey != null) {
      // The pickers are tapped directly; no focus to move.
    } else if (state.passwordErrorKey != null) {
      _passwordFocus.requestFocus();
    } else if (state.confirmPasswordErrorKey != null) {
      _confirmPasswordFocus.requestFocus();
    }
  }

  Future<void> _submitGoogle() async {
    final cubit = context.read<SignUpCubit>();
    final preferredLanguage = Localizations.localeOf(context).languageCode;
    await cubit.submitGoogle(preferredLanguage: preferredLanguage);
  }

  Future<void> _continueAsGuest() async {
    await context.read<AuthCubit>().continueAsGuest();
    if (!mounted) return;
    GoRouter.of(context).go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocConsumer<SignUpCubit, SignUpState>(
      listener: (context, state) {
        if (state.isSuccess) {
          GoRouter.of(context).go('/home');
        }
      },
      builder: (context, state) {
        return AuthScaffold(
          title: AuthTitle(text: l10n.signUpTitle),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppDimens.signUpTitleToFormGap),
              AutofillGroup(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppTextField(
                      label: l10n.nameLabel,
                      hint: l10n.nameHint,
                      controller: _nameController,
                      focusNode: _nameFocus,
                      keyboardType: TextInputType.name,
                      textCapitalization: TextCapitalization.words,
                      autofillHints: const [AutofillHints.name],
                      textInputAction: TextInputAction.next,
                      errorText: state.nameErrorKey == null
                          ? null
                          : localizeAuthError(context, state.nameErrorKey!),
                    ),
                    const SizedBox(height: AppDimens.fieldGap),
                    AppTextField(
                      label: l10n.emailLabel,
                      hint: l10n.emailHint,
                      controller: _emailController,
                      focusNode: _emailFocus,
                      keyboardType: TextInputType.emailAddress,
                      autofillHints: const [AutofillHints.email],
                      textInputAction: TextInputAction.next,
                      errorText: state.emailErrorKey == null
                          ? null
                          : localizeAuthError(context, state.emailErrorKey!),
                    ),
                    const SizedBox(height: AppDimens.fieldGap),
                    PhoneField(
                      label: l10n.phoneLabel,
                      nationalController: _nationalPhoneController,
                      focusNode: _phoneFocus,
                      textInputAction: TextInputAction.next,
                      onCountryChanged: (country) {
                        _isoCode = country.isoCode;
                        _dialCode = country.dialCode;
                      },
                      errorText: state.phoneErrorKey == null
                          ? null
                          : localizeAuthError(context, state.phoneErrorKey!),
                    ),
                    const SizedBox(height: AppDimens.fieldGap),
                    NationalityPickerField(
                      label: l10n.profileNationalityLabel,
                      selectedIsoCode: _nationalityIso,
                      errorMessage: state.nationalityErrorKey == null
                          ? null
                          : localizeAuthError(
                              context,
                              state.nationalityErrorKey!,
                            ),
                      onChanged: (country) {
                        setState(() => _nationalityIso = country.isoCode);
                      },
                    ),
                    const SizedBox(height: AppDimens.fieldGap),
                    DobPickerField(
                      label: l10n.profileDateOfBirthLabel,
                      selectedDateKey: _dateOfBirth,
                      errorMessage: state.dateOfBirthErrorKey == null
                          ? null
                          : localizeAuthError(
                              context,
                              state.dateOfBirthErrorKey!,
                            ),
                      onPicked: (dateKey) {
                        if (!mounted) return;
                        setState(() => _dateOfBirth = dateKey);
                      },
                    ),
                    const SizedBox(height: AppDimens.fieldGap),
                    PasswordField(
                      label: l10n.passwordLabel,
                      controller: _passwordController,
                      focusNode: _passwordFocus,
                      helperText: l10n.passwordHelper,
                      autofillHints: const [AutofillHints.newPassword],
                      textInputAction: TextInputAction.next,
                      errorText: state.passwordErrorKey == null
                          ? null
                          : localizeAuthError(context, state.passwordErrorKey!),
                    ),
                    PasswordField(
                      label: l10n.confirmPasswordLabel,
                      controller: _confirmPasswordController,
                      focusNode: _confirmPasswordFocus,
                      autofillHints: const [AutofillHints.newPassword],
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _submit(),
                      errorText: state.confirmPasswordErrorKey == null
                          ? null
                          : localizeAuthError(
                              context,
                              state.confirmPasswordErrorKey!,
                            ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppDimens.signUpFormToButtonGap),
              AuthErrorBanner(errorKey: state.errorKey),
              PrimaryButton(
                label: l10n.signUpButton,
                onPressed: _submit,
                isLoading: state.isLoading,
              ),
              const SizedBox(height: AppDimens.signUpButtonToFooterGap),
              const OrDivider(),
              const SizedBox(height: AppDimens.orDividerGap),
              GoogleAuthButton(
                onPressed: state.isLoading ? null : _submitGoogle,
                isLoading: state.isLoading,
              ),
            ],
          ),
          footerGap: AppDimens.signUpButtonToFooterGap,
          footer: Column(
            children: [
              AuthSwitchPrompt(
                prompt: l10n.alreadyHaveAccount,
                actionText: l10n.signInAction,
                onAction: () => GoRouter.of(context).go('/signin'),
              ),
              const SizedBox(height: AppDimens.signUpFooterToGuestGap),
              Center(
                child: AppTextLink(
                  text: l10n.continueAsGuest,
                  style: AppTextStyles.guestLink,
                  onPressed: _continueAsGuest,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
