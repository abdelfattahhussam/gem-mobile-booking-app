import 'package:flutter/material.dart';

import '../theme/app_text_styles.dart';

/// Variant of [AppTextLink].
enum AppTextLinkVariant {
  /// Orange text without an underline.
  primary,

  /// Orange underlined text.
  primaryUnderlined,
}

/// Reusable inline text link used by auth footers and helper actions.
class AppTextLink extends StatelessWidget {
  const AppTextLink({
    super.key,
    required this.text,
    required this.onPressed,
    this.variant = AppTextLinkVariant.primary,
    this.style,
  });

  final String text;
  final VoidCallback? onPressed;
  final AppTextLinkVariant variant;

  /// Optional style override (e.g. guest link styling).
  final TextStyle? style;

  TextStyle get _style {
    if (style != null) {
      return style!;
    }
    switch (variant) {
      case AppTextLinkVariant.primary:
        return AppTextStyles.primaryLink;
      case AppTextLinkVariant.primaryUnderlined:
        return AppTextStyles.primaryUnderlinedLink;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onPressed,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
        child: Text(text, style: _style, textAlign: TextAlign.center),
      ),
    );
  }
}
