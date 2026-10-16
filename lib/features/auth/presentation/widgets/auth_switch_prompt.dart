import 'package:flutter/material.dart';

import '../../../../core/widgets/app_text_link.dart';
import '../../../../core/theme/app_text_styles.dart';

/// Footer prompt: regular prompt text followed by an underlined orange action.
class AuthSwitchPrompt extends StatelessWidget {
  const AuthSwitchPrompt({
    super.key,
    required this.prompt,
    required this.actionText,
    required this.onAction,
  });

  final String prompt;
  final String actionText;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(
            prompt,
            style: AppTextStyles.footerText,
            textAlign: TextAlign.center,
          ),
        ),
        AppTextLink(
          text: actionText,
          onPressed: onAction,
          variant: AppTextLinkVariant.primaryUnderlined,
        ),
      ],
    );
  }
}
