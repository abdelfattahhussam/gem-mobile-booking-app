import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../../booking/presentation/widgets/booking_calendar_sheet.dart';

/// Sign-up / Personal Info date-of-birth field.
///
/// Reuses the GEM booking calendar in birth mode (no separate picker); the
/// selected value is the raw `YYYY-MM-DD` key and the row displays it
/// localized ("26 June, 2003" style).
class DobPickerField extends StatelessWidget {
  const DobPickerField({
    super.key,
    required this.label,
    required this.selectedDateKey,
    required this.onPicked,
    this.errorMessage,
    this.valueBuilder,
  });

  final String label;
  final String? selectedDateKey;
  final ValueChanged<String> onPicked;
  final String? errorMessage;

  /// Optional row-display formatter; defaults to the localized date.
  final String Function(String dateKey)? valueBuilder;

  String _display(BuildContext context, String dateKey) {
    if (valueBuilder != null) return valueBuilder!(dateKey);
    final parsed = DateTime.tryParse(dateKey);
    if (parsed == null) return dateKey;
    final locale = Localizations.localeOf(context).toString();
    final pattern = DateFormat.yMMMMd(locale);
    try {
      return pattern.format(parsed);
    } catch (_) {
      return DateFormat.yMMMMd('en').format(parsed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasValue = selectedDateKey != null && selectedDateKey!.isNotEmpty;

    return LabeledField(
      label: label,
      errorText: errorMessage,
      child: GestureDetector(
        key: const ValueKey('dob_picker'),
        onTap: () async {
          final picked = await showBookingCalendarDialog(
            context,
            availableDateKeys: const <String>{},
            selectedDateKey: selectedDateKey,
            birthMode: true,
          );
          if (picked != null) {
            onPicked(picked);
          }
        },
        child: InputDecorator(
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
          child: Text(
            hasValue ? _display(context, selectedDateKey!) : '',
            style: AppTextStyles.fieldText.copyWith(
              color: hasValue ? AppColors.textMain : AppColors.iconMuted,
            ),
          ),
        ),
      ),
    );
  }
}
