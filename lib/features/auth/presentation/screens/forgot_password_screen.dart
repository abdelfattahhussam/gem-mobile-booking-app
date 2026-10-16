import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/app_text_link.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../cubit/forgot_password_cubit.dart';
import '../auth_messages.dart';
import '../widgets/auth_error_banner.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/auth_title.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final TextEditingController _emailController = TextEditingController();
  final FocusNode _emailFocus = FocusNode();

  @override
  void dispose() {
    _emailController.dispose();
    _emailFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final cubit = context.read<ForgotPasswordCubit>();
    await cubit.submit(_emailController.text);
    if (!mounted) return;
    final state = cubit.state;
    if (!state.isEmailSent && state.emailErrorKey != null) {
      _emailFocus.requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocBuilder<ForgotPasswordCubit, ForgotPasswordState>(
      builder: (context, state) {
        return AuthScaffold(
          title: AuthTitle(
            text: state.isEmailSent ? l10n.checkEmailTitle : l10n.forgotTitle,
          ),
          body: state.isEmailSent
              ? _buildSuccessBody(context, l10n, state)
              : _buildFormBody(context, l10n, state),
          footer: AppTextLink(
            text: l10n.backToSignIn,
            variant: AppTextLinkVariant.primaryUnderlined,
            onPressed: () => GoRouter.of(context).go('/signin'),
          ),
        );
      },
    );
  }

  Widget _buildFormBody(
    BuildContext context,
    AppLocalizations l10n,
    ForgotPasswordState state,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: AppDimens.forgotTitleToSubtitleGap),
        Text(l10n.forgotSubtitle, style: AppTextStyles.subtitle),
        const SizedBox(height: AppDimens.forgotSubtitleToFieldGap),
        AutofillGroup(
          child: AppTextField(
            label: l10n.emailLabel,
            hint: l10n.emailHint,
            controller: _emailController,
            focusNode: _emailFocus,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
            errorText: state.emailErrorKey == null
                ? null
                : localizeAuthError(context, state.emailErrorKey!),
          ),
        ),
        const SizedBox(height: AppDimens.forgotFieldToButtonGap),
        AuthErrorBanner(errorKey: state.errorKey),
        PrimaryButton(
          label: l10n.sendResetLinkButton,
          onPressed: _submit,
          isLoading: state.isLoading,
        ),
      ],
    );
  }

  Widget _buildSuccessBody(
    BuildContext context,
    AppLocalizations l10n,
    ForgotPasswordState state,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: AppDimens.forgotTitleToSubtitleGap),
        Text(
          l10n.checkEmailBody(state.sentEmail ?? ''),
          style: AppTextStyles.subtitle,
        ),
        const SizedBox(height: AppDimens.forgotFieldToButtonGap),
        PrimaryButton(
          label: l10n.backToSignInButton,
          onPressed: () => GoRouter.of(context).go('/signin'),
        ),
        const SizedBox(height: AppDimens.orDividerGap),
        Center(
          child: state.canResend
              ? AppTextLink(
                  text: l10n.resend,
                  onPressed: () =>
                      context.read<ForgotPasswordCubit>().resend(),
                )
              : Text(
                  l10n.resendIn(state.resendCooldown),
                  style: AppTextStyles.primaryLink,
                ),
        ),
      ],
    );
  }
}
