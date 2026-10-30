import 'package:flutter/material.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/utils/validators.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../auth/presentation/auth_messages.dart';
import '../../../data/profile_repository.dart';

/// Change-password screen for email/password accounts.
///
/// Uses the Firebase data source (current-password reauth + update) — there
/// is no back-end change at all. Google-only accounts see an explanatory
/// message instead of the form, and nothing is removable/creatable beyond
/// the existing single password entry point.
class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({super.key});

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _currentController = TextEditingController();
  final TextEditingController _newController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();
  final FocusNode _currentFocus = FocusNode();
  final FocusNode _newFocus = FocusNode();

  bool _saving = false;
  bool _obscureCurrent = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;
  String? _errorKey;

  @override
  void initState() {
    super.initState();
    // Loaded lazily in didChangeDependencies to keep the first frame light;
    // hasPasswordCredential is synchronous property access under the hood.
  }

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    _currentFocus.dispose();
    _newFocus.dispose();
    super.dispose();
  }

  String? _validateCurrent(String? value) {
    final l10n = AppLocalizations.of(context)!;
    if ((value ?? '').trim().isEmpty) {
      return l10n.changePasswordCurrentRequired;
    }
    return null;
  }

  String? _validateNew(String? value) {
    final key = Validators.password(value);
    return key == null ? null : localizeAuthErrorWith(
      AppLocalizations.of(context)!,
      key,
    );
  }

  String? _validateConfirm(String? value) {
    final l10n = AppLocalizations.of(context)!;
    final key = Validators.confirmPassword(value, _newController.text);
    return key == null
        ? null
        : localizeAuthErrorWith(l10n, key);
  }

  Future<void> _submit() async {
    final valid = _formKey.currentState?.validate() ?? false;
    if (!valid || _saving) return;

    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _saving = true;
      _errorKey = null;
    });

    try {
      final repository = ProfileRepository();
      await repository.changePassword(
        currentPassword: _currentController.text,
        newPassword: _newController.text,
      );
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.passwordChanged)));
      Navigator.of(context).pop();
    } catch (error) {
      if (!mounted) return;
      final recognized = error.toString().toLowerCase();
      final wrong = recognized.contains('wrong-password') ||
          recognized.contains('invalid-credential') ||
          recognized.contains('invalid-login-credentials');
      setState(() {
        _saving = false;
        _errorKey = wrong
            ? l10n.errorInvalidCurrentPassword
            : l10n.errorPasswordUpdate;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    bool canChange = false;
    try {
      canChange = ProfileRepository().hasPasswordCredential();
    } catch (_) {
      // Firebase unavailable (e.g. widget tests): show the notice view.
      canChange = false;
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textMain),
        centerTitle: true,
        title: Text(
          l10n.changePasswordTitle,
          style: const TextStyle(
            fontFamily: AppTextStyles.cairoFontFamily,
            fontWeight: FontWeight.w600,
            fontSize: 18,
            color: AppColors.textMain,
          ),
        ),
      ),
      body: SafeArea(
        child: canChange
            ? SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
                child: Form(
                  key: _formKey,
                  autovalidateMode: AutovalidateMode.disabled,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _PasswordField(
                        controller: _currentController,
                        focusNode: _currentFocus,
                        label: l10n.changePasswordCurrentLabel,
                        obscure: _obscureCurrent,
                        onToggle: () =>
                            setState(() => _obscureCurrent = !_obscureCurrent),
                        validator: _validateCurrent,
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: 12),
                      _PasswordField(
                        controller: _newController,
                        focusNode: _newFocus,
                        label: l10n.changePasswordNewLabel,
                        obscure: _obscureNew,
                        onToggle: () => setState(() => _obscureNew = !_obscureNew),
                        validator: _validateNew,
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: 12),
                      _PasswordField(
                        controller: _confirmController,
                        label: l10n.changePasswordConfirmLabel,
                        obscure: _obscureConfirm,
                        onToggle: () =>
                            setState(() => _obscureConfirm = !_obscureConfirm),
                        validator: _validateConfirm,
                        textInputAction: TextInputAction.done,
                      ),
                      if (_errorKey != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          _errorKey!,
                          style: AppTextStyles.fieldText.copyWith(
                            color: AppColors.error,
                            fontSize: 14,
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 56,
                        child: _saving
                            ? const Center(
                                child: SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                    color: AppColors.primary,
                                    strokeWidth: 2.4,
                                  ),
                                ),
                              )
                            : ElevatedButton(
                                key: const ValueKey('change_password_submit'),
                                onPressed: _submit,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  foregroundColor: AppColors.onPrimary,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                child: Text(
                                  l10n.changePasswordSubmit,
                                  style: const TextStyle(
                                    fontFamily: AppTextStyles.cairoFontFamily,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
              )
            : Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  l10n.changePasswordNotAvailable,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.fieldPlaceholder,
                ),
              ),
      ),
    );
  }
}

/// Password input row shared by the three change-password fields.
class _PasswordField extends StatelessWidget {
  const _PasswordField({
    required this.controller,
    required this.label,
    required this.obscure,
    required this.onToggle,
    required this.validator,
    required this.textInputAction,
    this.focusNode,
  });

  final TextEditingController controller;
  final String label;
  final bool obscure;
  final VoidCallback onToggle;
  final String? Function(String?) validator;
  final TextInputAction textInputAction;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      focusNode: focusNode,
      obscureText: obscure,
      autovalidateMode: AutovalidateMode.disabled,
      keyboardType: TextInputType.visiblePassword,
      autocorrect: false,
      enableSuggestions: false,
      textInputAction: textInputAction,
      style: AppTextStyles.fieldText,
      decoration: InputDecoration(
        border: const OutlineInputBorder(),
        enabledBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: AppColors.inputBorder),
        ),
        labelText: label,
        suffixIcon: IconButton(
          onPressed: onToggle,
          icon: Icon(
            obscure
                ? Icons.visibility_off_outlined
                : Icons.visibility_outlined,
            color: AppColors.iconMuted,
          ),
        ),
      ),
      validator: validator,
    );
  }
}