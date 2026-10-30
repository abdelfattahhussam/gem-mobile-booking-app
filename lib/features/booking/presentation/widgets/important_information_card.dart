import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../l10n/app_localizations.dart';

/// "Important information" card: fixed museum notices rendered from
/// localized strings with bold lead-ins and the orange free-admission line.
class ImportantInformationCard extends StatelessWidget {
  const ImportantInformationCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final bodyStyle = AppTextStyles.fieldText.copyWith(
      fontSize: 13,
      height: 20 / 13,
      color: AppColors.textSecondary,
    );
    final leadStyle = bodyStyle.copyWith(
      fontWeight: FontWeight.w700,
      color: AppColors.textMain,
    );
    final orangeStyle = bodyStyle.copyWith(
      fontWeight: FontWeight.w500,
      color: AppColors.primary,
    );

    return Column(
      children: [
        _InfoBullet(
          children: [
            TextSpan(text: l10n.bookingInfoIdRequired, style: leadStyle),
            TextSpan(text: l10n.bookingInfoIdRequiredBody, style: bodyStyle),
            TextSpan(text: '\n${l10n.bookingInfoFreeAdmission}', style: orangeStyle),
          ],
        ),
        _InfoBullet(
          children: [
            TextSpan(text: l10n.bookingInfoAllWeek, style: leadStyle),
            TextSpan(text: ' ${l10n.bookingInfoAllWeekBody}', style: bodyStyle),
          ],
        ),
        _InfoBullet(
          children: [
            TextSpan(text: l10n.bookingInfoExcept, style: leadStyle),
            TextSpan(text: ' ${l10n.bookingInfoExceptBody}', style: bodyStyle),
          ],
        ),
      ],
    );
  }
}

/// One wrapped bullet line with the small orange square marker.
class _InfoBullet extends StatelessWidget {
  const _InfoBullet({required this.children});

  final List<InlineSpan> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 5,
            height: 5,
            margin: const EdgeInsets.only(top: 7),
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text.rich(
              TextSpan(children: children),
              style: AppTextStyles.fieldText,
            ),
          ),
        ],
      ),
    );
  }
}
