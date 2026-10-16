import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/app_text_styles.dart';
import 'app_text_field.dart';

/// Password input with a visibility toggle.
///
/// Obscured text uses Montserrat 24px; revealed text uses Cairo 14px.
class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    required this.label,
    this.controller,
    this.focusNode,
    this.hint,
    this.textInputAction,
    this.autofillHints,
    this.onChanged,
    this.onSubmitted,
    this.helperText,
    this.errorText,
    this.enabled = true,
  });

  final String label;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? hint;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final String? helperText;
  final String? errorText;
  final bool enabled;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _isVisible = false;

  void _toggleVisibility() {
    setState(() {
      _isVisible = !_isVisible;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      label: widget.label,
      controller: widget.controller,
      focusNode: widget.focusNode,
      hint: widget.hint,
      keyboardType: TextInputType.visiblePassword,
      textInputAction: widget.textInputAction,
      autofillHints: widget.autofillHints,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      helperText: widget.helperText,
      errorText: widget.errorText,
      enabled: widget.enabled,
      obscureText: !_isVisible,
      style: _isVisible
          ? AppTextStyles.fieldText
          : AppTextStyles.passwordObscured,
      suffix: GestureDetector(
        key: const Key('password_visibility_toggle'),
        behavior: HitTestBehavior.opaque,
        onTap: _toggleVisibility,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Semantics(
            button: true,
            label: _isVisible ? 'Hide password' : 'Show password',
            child: SvgPicture.asset(
              _isVisible
                  ? 'assets/icons/eye.svg'
                  : 'assets/icons/eye-slash.svg',
              width: 16,
              height: 16,
              excludeFromSemantics: true,
            ),
          ),
        ),
      ),
    );
  }
}
