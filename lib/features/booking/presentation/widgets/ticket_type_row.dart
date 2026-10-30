import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../l10n/app_localizations.dart';
import '../../models/booking_models.dart';
import 'ticket_quantity_stepper.dart';

/// Reusable single ticket-type row: optional eligibility info icon, the
/// localized display name, and the shared quantity stepper.
///
/// Rows are generated from catalog data by [TicketCategoryTile]; this widget
/// stays presentation-only so it can be reused wherever a ticket row is
/// needed (current scope: the expanded category list).
class TicketTypeRow extends StatelessWidget {
  const TicketTypeRow({
    super.key,
    required this.ticket,
    required this.quantity,
    required this.maxQuantity,
    required this.onIncrement,
    required this.onDecrement,
    this.enabled = true,
  });

  final TicketType ticket;
  final int quantity;

  /// Per-type quantity cap (`null` = unlimited).
  final int? maxQuantity;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final name = _localizedName(context);
    final canIncrement =
        enabled && (maxQuantity == null || quantity < maxQuantity!);
    final canDecrement = enabled && quantity > 0;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          if (ticket.requiresEligibilityProof) ...[
            Tooltip(
              triggerMode: TooltipTriggerMode.tap,
              message: _localizedEligibilityNotes(
                context,
                AppLocalizations.of(context)!,
              ),
              showDuration: const Duration(seconds: 5),
              child: const Icon(
                Icons.info_outline,
                size: 20,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Text(
              name,
              style: AppTextStyles.fieldLabel,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          TicketQuantityStepper(
            quantity: quantity,
            maxQuantity: maxQuantity,
            onIncrement: canIncrement ? onIncrement : () {},
            onDecrement: canDecrement ? onDecrement : () {},
          ),
        ],
      ),
    );
  }

  /// English display name with Arabic fallback, following existing behavior.
  String _localizedName(BuildContext context) {
    final isArabic = Directionality.of(context) == TextDirection.rtl;
    final preferred = isArabic ? ticket.nameAr : ticket.nameEn;
    return preferred.isNotEmpty
        ? preferred
        : (ticket.nameEn.isNotEmpty ? ticket.nameEn : ticket.nameAr);
  }

  /// Localized eligibility notes with English fallback.
  String _localizedEligibilityNotes(
    BuildContext context,
    AppLocalizations l10n,
  ) {
    final isArabic = Directionality.of(context) == TextDirection.rtl;
    final preferred =
        isArabic ? ticket.eligibilityNotesAr : ticket.eligibilityNotesEn;
    return preferred.isNotEmpty ? preferred : ticket.eligibilityNotesEn;
  }
}
