import 'package:flutter/material.dart';

import '../theme/app_dimens.dart';
import '../theme/app_text_styles.dart';

/// Reusable label + field + helper/error layout.
///
/// The error text replaces the helper text when both are provided.
class LabeledField extends StatelessWidget {
  const LabeledField({
    super.key,
    required this.label,
    required this.child,
    this.helperText,
    this.errorText,
  });

  final String label;
  final Widget child;
  final String? helperText;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final message = errorText ?? helperText;
    final isError = errorText != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: AppTextStyles.fieldLabel),
        const SizedBox(height: AppDimens.labelGap),
        child,
        if (message != null)
          SizedBox(
            height: AppDimens.helperRowHeight + AppDimens.helperGap,
            child: Padding(
              padding: const EdgeInsets.only(top: AppDimens.helperGap),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  message,
                  style: isError
                      ? AppTextStyles.errorText
                      : AppTextStyles.helperHint,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
