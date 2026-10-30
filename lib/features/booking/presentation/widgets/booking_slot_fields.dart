import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import 'booking_calendar_sheet.dart';
import 'booking_time_popup.dart';

/// "Select date" / "Select time" round fields backed by the visit slots
/// from the catalog. The date field opens the calendar dialog, the time
/// field opens the time popup, both per the Figma reference.
class BookingSlotField extends StatelessWidget {
  const BookingSlotField({
    super.key,
    required this.label,
    required this.icon,
    required this.value,
    required this.options,
    this.enabled = true,
    this.onSelected,
    this.calendarDateKeys,
    this.useTimePopup = false,
  });

  final String label;
  final IconData icon;
  final String? value;

  /// Generic option list; each option carries a title and an optional
  /// trailing note (e.g. remaining capacity for a time slot).
  final List<SlotOption> options;
  final bool enabled;
  final ValueChanged<SlotOption>? onSelected;

  /// When non-empty, tapping opens the Figma calendar dialog instead of the
  /// option sheet, and returns one of these raw slot-date keys.
  final Set<String>? calendarDateKeys;

  /// Opens the time-selection popup instead of the option bottom sheet.
  final bool useTimePopup;

  Future<void> _openOptions(BuildContext context) async {
    if (!enabled || onSelected == null) {
      return;
    }
    if (calendarDateKeys != null) {
      final selectedDateKey = await showBookingCalendarDialog(
        context,
        availableDateKeys: calendarDateKeys!,
        selectedDateKey: value,
      );
      if (selectedDateKey != null) {
        onSelected!(SlotOption(id: selectedDateKey, title: selectedDateKey));
      }
      return;
    }
    if (useTimePopup) {
      final selectedTimeId = await showBookingTimePopup(
        context,
        options: [
          for (final option in options) (id: option.id, title: option.title),
        ],
        selectedId: value,
      );
      if (selectedTimeId != null) {
        final match = options.where((option) => option.id == selectedTimeId);
        if (match.isNotEmpty) {
          onSelected!(match.first);
        }
      }
      return;
    }
    if (options.isEmpty) {
      return;
    }
    final selected = await showModalBottomSheet<SlotOption>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => _SlotOptionSheet(
        title: label,
        options: options,
      ),
    );
    if (selected != null) {
      onSelected!(selected);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: const BorderSide(color: AppColors.inputBorder),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () => _openOptions(context),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  value ?? label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.fieldText.copyWith(
                    color: value == null
                        ? AppColors.textSecondary
                        : AppColors.textMain,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Icon(icon, size: 20, color: AppColors.primary),
            ],
          ),
        ),
      ),
    );
  }
}

/// One selectable option inside [BookingSlotField]'s bottom sheet.
class SlotOption {
  const SlotOption({required this.id, required this.title, this.note});

  final String id;
  final String title;
  final String? note;
}

/// Bottom-sheet option list shared by the date and time fields.
class _SlotOptionSheet extends StatelessWidget {
  const _SlotOptionSheet({required this.title, required this.options});

  final String title;
  final List<SlotOption> options;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Text(
              title,
              style: AppTextStyles.fieldLabel.copyWith(fontSize: 16),
            ),
          ),
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              padding: const EdgeInsets.only(bottom: 12),
              itemCount: options.length,
              itemBuilder: (context, index) {
                final option = options[index];
                return ListTile(
                  title: Text(option.title, style: AppTextStyles.fieldText),
                  trailing: option.note == null
                      ? null
                      : Text(
                          option.note!,
                          style: const TextStyle(
                            fontFamily: AppTextStyles.cairoFontFamily,
                            fontSize: 12,
                            color: AppColors.titleBrown,
                          ),
                        ),
                  onTap: () => Navigator.of(context).pop(option),
                  selected: false,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 20),
                  dense: options.length > 10,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
