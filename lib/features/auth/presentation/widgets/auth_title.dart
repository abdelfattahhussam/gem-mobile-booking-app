import 'package:flutter/material.dart';

import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_text_styles.dart';

/// Auth screen title (Cairo 600, 24/36, titleBrown, max width 195).
///
/// Titles wrap naturally; line breaks come from localized strings.
class AuthTitle extends StatelessWidget {
  const AuthTitle({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: AppDimens.authTitleMaxWidth),
      child: Text(text, style: AppTextStyles.authTitle),
    );
  }
}
