import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../models/booking_models.dart';
import 'ticket_type_row.dart';

/// Expandable nationality group ("Egyptians", "Arabs or other
/// nationalities", ...) listing its ticket types with steppers.
///
/// Rows are generated from the catalog [ticketTypes] order via the reusable
/// [TicketTypeRow]; quantities live in the page state and changes are
/// forwarded through [onIncrement]/[onDecrement].
class TicketCategoryTile extends StatelessWidget {
  const TicketCategoryTile({
    super.key,
    required this.title,
    required this.ticketTypes,
    required this.quantities,
    required this.maxQuantity,
    required this.onIncrement,
    required this.onDecrement,
    this.enabled = true,
    this.initiallyExpanded = false,
  });

  final String title;

  final List<TicketType> ticketTypes;

  /// Current quantity per ticket-type id.
  final Map<String, int> quantities;

  /// Per-type quantity cap (`null` = unlimited).
  final int? maxQuantity;

  final ValueChanged<TicketType> onIncrement;
  final ValueChanged<TicketType> onDecrement;
  final bool enabled;
  final bool initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        initiallyExpanded: initiallyExpanded,
        tilePadding: const EdgeInsets.symmetric(horizontal: 16),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        collapsedShape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
          side: BorderSide(color: Color(0xFFF1F1F1)),
        ),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
          side: BorderSide(color: Color(0xFFF1F1F1)),
        ),
        backgroundColor: const Color(0xC7FFFFFF), // white 78%
        collapsedBackgroundColor: const Color(0x66FFFFFF), // white 40%
        iconColor: AppColors.iconMuted,
        collapsedIconColor: AppColors.iconMuted,
        title: Text(
          title,
          style: AppTextStyles.fieldLabel.copyWith(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
        children: [
          for (final ticket in ticketTypes)
            TicketTypeRow(
              ticket: ticket,
              quantity: quantities[ticket.id] ?? 0,
              maxQuantity: maxQuantity,
              enabled: enabled,
              onIncrement: () => onIncrement(ticket),
              onDecrement: () => onDecrement(ticket),
            ),
        ],
      ),
    );
  }
}
