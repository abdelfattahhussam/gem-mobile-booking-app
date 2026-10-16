import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';

/// Reusable decorated input container ("glass" field shell).
///
/// Handles fill color, border color, radius, and focus/error border states.
class GlassInput extends StatelessWidget {
  const GlassInput({
    super.key,
    required this.child,
    this.isFocused = false,
    this.hasError = false,
    this.height = AppDimens.inputHeight,
    this.padding = const EdgeInsets.symmetric(
      horizontal: AppDimens.inputPaddingHorizontal,
      vertical: AppDimens.inputPaddingVertical,
    ),
  });

  final Widget child;
  final bool isFocused;
  final bool hasError;
  final double height;
  final EdgeInsetsGeometry padding;

  Color get _borderColor {
    if (hasError) {
      return AppColors.error;
    }
    if (isFocused) {
      return AppColors.primary;
    }
    return AppColors.inputBorder;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.inputFill,
        borderRadius: BorderRadius.circular(AppDimens.inputRadius),
        border: Border.all(color: _borderColor, width: 1),
      ),
      child: child,
    );
  }
}
