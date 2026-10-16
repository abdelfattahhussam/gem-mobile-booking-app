import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Shared GEM authentication typography.
abstract final class AppTextStyles {
  static const String cairoFontFamily = 'Cairo';
  static const String montserratFontFamily = 'Montserrat';

  /// Auth screen title.
  static const TextStyle authTitle = TextStyle(
    fontFamily: cairoFontFamily,
    fontWeight: FontWeight.w600,
    fontSize: 24,
    height: 36 / 24,
    color: AppColors.titleBrown,
  );

  /// Field label above an input.
  static const TextStyle fieldLabel = TextStyle(
    fontFamily: cairoFontFamily,
    fontWeight: FontWeight.w500,
    fontSize: 14,
    height: 20 / 14,
    color: AppColors.textMain,
  );

  /// Entered text inside a field.
  static const TextStyle fieldText = TextStyle(
    fontFamily: cairoFontFamily,
    fontWeight: FontWeight.w400,
    fontSize: 14,
    height: 24 / 14,
    color: AppColors.textMain,
  );

  /// Placeholder text inside a field.
  static const TextStyle fieldPlaceholder = TextStyle(
    fontFamily: cairoFontFamily,
    fontWeight: FontWeight.w400,
    fontSize: 14,
    height: 24 / 14,
    color: AppColors.textSecondary,
  );

  /// Obscured password characters.
  static const TextStyle passwordObscured = TextStyle(
    fontFamily: montserratFontFamily,
    fontWeight: FontWeight.w400,
    fontSize: 24,
    height: 24 / 24,
    color: AppColors.textSecondary,
  );

  /// Password helper / hint text under a field.
  static const TextStyle helperHint = TextStyle(
    fontFamily: cairoFontFamily,
    fontWeight: FontWeight.w400,
    fontSize: 14,
    height: 20 / 14,
    color: AppColors.primary,
  );

  /// Field-level and banner error text.
  static const TextStyle errorText = TextStyle(
    fontFamily: cairoFontFamily,
    fontWeight: FontWeight.w400,
    fontSize: 12,
    height: 20 / 12,
    color: AppColors.error,
  );

  /// Primary button label.
  static const TextStyle buttonText = TextStyle(
    fontFamily: cairoFontFamily,
    fontWeight: FontWeight.w600,
    fontSize: 18,
    height: 22 / 18,
    color: AppColors.onPrimary,
  );

  /// Footer prompt text (e.g. "Already have an account?").
  static const TextStyle footerText = TextStyle(
    fontFamily: cairoFontFamily,
    fontWeight: FontWeight.w400,
    fontSize: 12,
    height: 18 / 12,
    color: AppColors.titleBrown,
  );

  /// Guest action link.
  static const TextStyle guestLink = TextStyle(
    fontFamily: montserratFontFamily,
    fontWeight: FontWeight.w400,
    fontSize: 12,
    height: 18 / 12,
    color: AppColors.guestText,
  );

  /// Inline primary link (e.g. "Forgot password?").
  static const TextStyle primaryLink = TextStyle(
    fontFamily: cairoFontFamily,
    fontWeight: FontWeight.w400,
    fontSize: 12,
    height: 18 / 12,
    color: AppColors.primary,
  );

  /// Underlined primary link used in footer prompts.
  static const TextStyle primaryUnderlinedLink = TextStyle(
    fontFamily: cairoFontFamily,
    fontWeight: FontWeight.w400,
    fontSize: 12,
    height: 18 / 12,
    color: AppColors.primary,
    decoration: TextDecoration.underline,
    decorationColor: AppColors.primary,
  );

  /// Google button label.
  static const TextStyle googleButtonText = TextStyle(
    fontFamily: cairoFontFamily,
    fontWeight: FontWeight.w600,
    fontSize: 16,
    height: 22 / 16,
    color: AppColors.textMain,
  );

  /// Forgot-password subtitle.
  static const TextStyle subtitle = TextStyle(
    fontFamily: cairoFontFamily,
    fontWeight: FontWeight.w400,
    fontSize: 14,
    height: 20 / 14,
    color: AppColors.textSecondary,
  );
}
