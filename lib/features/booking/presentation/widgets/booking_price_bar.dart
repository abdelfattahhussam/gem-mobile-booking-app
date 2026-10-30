import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../l10n/app_localizations.dart';

/// Bottom-pinned price bar with the primary Continue action.
/// Shows the localized label only (numbers/amounts are supplied by caller).
class BookingPriceBar extends StatelessWidget {
  const BookingPriceBar({
    super.key,
    required this.priceLabel,
    required this.buttonLabel,
    required this.enabled,
    required this.isProcessing,
    required this.onPressed,
  });

  /// Pre-formatted amount (e.g. "200 EGP").
  final String priceLabel;
  final String buttonLabel;
  final bool enabled;
  final bool isProcessing;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final canInteract = enabled && !isProcessing;
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFFF2EDE3),
        boxShadow: [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 12,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    l10n.bookingPrice,
                    style: _priceTitleStyle,
                  ),
                  const Spacer(),
                  Text(
                    priceLabel,
                    style: AppTextStyles.fieldLabel.copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _ContinueButton(
                label: buttonLabel,
                enabled: canInteract,
                isProcessing: isProcessing,
                onPressed: onPressed,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

const TextStyle _priceTitleStyle = TextStyle(
  fontFamily: AppTextStyles.cairoFontFamily,
  fontWeight: FontWeight.w400,
  fontSize: 16,
  color: AppColors.textSecondary,
);

/// Full-width rounded CTA matching the design: orange when enabled,
/// gray and non-interactive when disabled, spinner while processing.
class _ContinueButton extends StatelessWidget {
  const _ContinueButton({
    required this.label,
    required this.enabled,
    required this.isProcessing,
    required this.onPressed,
  });

  final String label;
  final bool enabled;
  final bool isProcessing;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final background = enabled ? AppColors.primary : const Color(0xFFD8D4CB);
    return SizedBox(
      height: 52,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: background,
          foregroundColor: Colors.white,
          disabledBackgroundColor: background,
          disabledForegroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        onPressed: enabled && !isProcessing ? onPressed : null,
        child: isProcessing
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Colors.white,
                ),
              )
            : Text(
                label,
                style: AppTextStyles.buttonText,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
      ),
    );
  }
}
