import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/app_text_link.dart';
import '../../../../core/widgets/password_field.dart';
import '../../../../core/widgets/phone_field.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../cubit/sign_in_cubit.dart';
import '../auth_messages.dart';
import '../widgets/auth_error_banner.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/auth_switch_prompt.dart';
import '../widgets/auth_title.dart';
import '../widgets/google_auth_button.dart';
import '../widgets/or_divider.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final TextEditingController _identifierController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final FocusNode _identifierFocus = FocusNode();
  final FocusNode _passwordFocus = FocusNode();

  String _isoCode = 'EG';
  String _dialCode = '20';

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    _identifierFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final cubit = context.read<SignInCubit>();
    final preferredLanguage = Localizations.localeOf(context).languageCode;

    if (cubit.state.mode == SignInMode.phone) {
      await cubit.submitPhone(
        national: _identifierController.text,
        isoCode: _isoCode,
        dialCode: _dialCode,
        password: _passwordController.text,
        preferredLanguage: preferredLanguage,
      );
    } else {
      await cubit.submitEmail(
        email: _identifierController.text,
        password: _passwordController.text,
        preferredLanguage: preferredLanguage,
      );
    }

    if (!mounted) return;
    final state = cubit.state;
    if (state.isSuccess) {
      return;
    }
    if (state.identifierErrorKey != null) {
      _identifierFocus.requestFocus();
    } else if (state.passwordErrorKey != null) {
      _passwordFocus.requestFocus();
    }
  }

  Future<void> _submitGoogle() async {
    final cubit = context.read<SignInCubit>();
    final preferredLanguage = Localizations.localeOf(context).languageCode;
    await cubit.signInWithGoogle(preferredLanguage: preferredLanguage);
  }

  void _toggleMode() {
    context.read<SignInCubit>().toggleMode();
    _identifierController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocConsumer<SignInCubit, SignInState>(
      listener: (context, state) {
        if (state.isSuccess) {
          GoRouter.of(context).go('/home');
        }
      },
      builder: (context, state) {
        final isPhoneMode = state.mode == SignInMode.phone;

        return AuthScaffold(
          title: AuthTitle(text: l10n.signInTitle),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppDimens.signInTitleToFormGap),
              AutofillGroup(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (isPhoneMode)
                      PhoneField(
                        label: l10n.phoneLabel,
                        nationalController: _identifierController,
                        focusNode: _identifierFocus,
                        textInputAction: TextInputAction.next,
                        onCountryChanged: (country) {
                          _isoCode = country.isoCode;
                          _dialCode = country.dialCode;
                        },
                        errorText: state.identifierErrorKey == null
                            ? null
                            : localizeAuthError(
                                context,
                                state.identifierErrorKey!,
                              ),
                      )
                    else
                      AppTextField(
                        label: l10n.emailLabel,
                        hint: l10n.emailHint,
                        controller: _identifierController,
                        focusNode: _identifierFocus,
                        keyboardType: TextInputType.emailAddress,
                        autofillHints: const [AutofillHints.email],
                        textInputAction: TextInputAction.next,
                        errorText: state.identifierErrorKey == null
                            ? null
                            : localizeAuthError(
                                context,
                                state.identifierErrorKey!,
                              ),
                      ),
                    const SizedBox(height: AppDimens.fieldGap),
                    PasswordField(
                      label: l10n.passwordLabel,
                      controller: _passwordController,
                      focusNode: _passwordFocus,
                      autofillHints: const [AutofillHints.password],
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _submit(),
                      errorText: state.passwordErrorKey == null
                          ? null
                          : localizeAuthError(context, state.passwordErrorKey!),
                    ),
                    const SizedBox(height: AppDimens.signInLinksTopGap),
                    Row(
                      children: [
                        AppTextLink(
                          text: isPhoneMode
                              ? l10n.useEmailInstead
                              : l10n.usePhoneInstead,
                          onPressed: state.isLoading ? null : _toggleMode,
                        ),
                        const Spacer(),
                        AppTextLink(
                          text: l10n.forgotPasswordLink,
                          onPressed: () =>
                              GoRouter.of(context).push('/forgot-password'),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppDimens.signInLinksBottomGap),
                  ],
                ),
              ),
              AuthErrorBanner(errorKey: state.errorKey),
              PrimaryButton(
                label: l10n.signInButton,
                onPressed: _submit,
                isLoading: state.isLoading,
              ),
              const SizedBox(height: AppDimens.orDividerGap),
              const OrDivider(),
              const SizedBox(height: AppDimens.orDividerGap),
              GoogleAuthButton(
                onPressed: state.isLoading ? null : _submitGoogle,
                isLoading: state.isLoading,
              ),
            ],
          ),
          footer: AuthSwitchPrompt(
            prompt: l10n.dontHaveAccount,
            actionText: l10n.signUpAction,
            onAction: () => GoRouter.of(context).go('/signup'),
          ),
        );
      },
    );
  }
}
