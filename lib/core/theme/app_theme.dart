import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_text_styles.dart';

/// Shared GEM application theme.
abstract final class AppTheme {
  static ThemeData light() {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.light(
        primary: AppColors.primary,
        onPrimary: AppColors.onPrimary,
        surface: AppColors.background,
        onSurface: AppColors.textMain,
        error: AppColors.error,
        onError: Colors.white,
      ),
    );

    return base.copyWith(
      textTheme: base.textTheme.apply(
        fontFamily: AppTextStyles.cairoFontFamily,
        bodyColor: AppColors.textMain,
        displayColor: AppColors.textMain,
      ),
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: AppColors.textMain,
        selectionColor: AppColors.primary,
        selectionHandleColor: AppColors.primary,
      ),
      splashFactory: InkRipple.splashFactory,
    );
  }
}
