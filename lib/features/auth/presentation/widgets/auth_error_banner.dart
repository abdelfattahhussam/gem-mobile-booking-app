import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../auth_messages.dart';

/// Form-level authentication error shown above the primary button.
class AuthErrorBanner extends StatelessWidget {
  const AuthErrorBanner({super.key, required this.errorKey});

  /// Localization key produced by validators or [AuthErrorMapper].
  final String? errorKey;

  @override
  Widget build(BuildContext context) {
    final key = errorKey;
    if (key == null || key.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: AppDimens.labelGap),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.25)),
      ),
      child: Text(
        localizeAuthError(context, key),
        style: AppTextStyles.errorText,
        textAlign: TextAlign.center,
      ),
    );
  }
}
