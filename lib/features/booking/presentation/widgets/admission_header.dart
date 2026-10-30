import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../l10n/app_localizations.dart';

/// GEM admission-ticket screen header: orange accent bar, GEM wordmark
/// with the Eye of Horus, and the localized screen subtitle.
///
/// [onBack] renders a compact trailing back button that hands navigation
/// back to the page (Router-aware), without colliding with the wordmark.
class AdmissionHeader extends StatelessWidget {
  const AdmissionHeader({super.key, this.onBack});

  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            width: 5,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Image.asset(
                'assets/images/home/gem_wordmark.png',
                height: 26,
                fit: BoxFit.contain,
                semanticLabel: l10n.homeWordmarkLabel,
              ),
              const SizedBox(height: 2),
              Text(
                l10n.homeAdmissionTicket,
                style: const TextStyle(
                  fontFamily: AppTextStyles.cairoFontFamily,
                  fontWeight: FontWeight.w400,
                  fontSize: 12,
                  height: 18 / 12,
                  color: AppColors.titleBrown,
                ),
              ),
            ],
          ),
          const Spacer(),
          if (onBack != null)
            // Compact leading-aligned (trailing-side) arrow; the header keeps
            // its height via IntrinsicHeight so the button never overlaps
            // the wordmark.
            Align(
              alignment: Alignment.topCenter,
              child: SizedBox(
                width: 34,
                height: 34,
                child: Material(
                  color: AppColors.primary,
                  shape: const CircleBorder(),
                  child: InkWell(
                    onTap: onBack,
                    customBorder: const CircleBorder(),
                    child: const Icon(
                      Icons.arrow_back,
                      size: 18,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
