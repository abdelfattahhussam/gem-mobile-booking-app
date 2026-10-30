import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/country_data.dart';
import '../../../../core/utils/gem_countries.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/widgets/labeled_field.dart';

/// Selectable nationality rows shown by the nationality picker sheets
/// (sign-up and Personal Info share one list).
Future<CountryEntry?> showGemNationalitySheet(
  BuildContext context, {
  String? selectedIsoCode,
}) {
  return showModalBottomSheet<CountryEntry>(
    context: context,
    backgroundColor: AppColors.background,
    showDragHandle: true,
    builder: (sheetContext) {
      return SafeArea(
        top: false,
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: gemNationalities.length,
          itemBuilder: (context, index) {
            final country = gemNationalities[index];
            final locale = Localizations.localeOf(context).toString();
            final isSelected = country.isoCode == selectedIsoCode;
            return ListTile(
              key: ValueKey(country.isoCode),
              title: Text(
                country.nameFor(locale),
                style: AppTextStyles.fieldText.copyWith(
                  color: isSelected ? AppColors.primary : AppColors.textMain,
                ),
              ),
              onTap: () => Navigator.of(sheetContext).pop(country),
            );
          },
        ),
      );
    },
  );
}

/// Sign-up nationality field: opens the shared nationality sheet and shows
/// the chosen nationality (or localized "choose" hint) as the value.
class NationalityPickerField extends StatelessWidget {
  const NationalityPickerField({
    super.key,
    required this.label,
    required this.selectedIsoCode,
    required this.onChanged,
    this.errorMessage,
  });

  final String label;
  final String? selectedIsoCode;
  final ValueChanged<CountryEntry> onChanged;
  final String? errorMessage;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final selected = selectedIsoCode == null
        ? null
        : countryFromIso(selectedIsoCode!);

    return LabeledField(
      label: label,
      errorText: errorMessage,
      child: GestureDetector(
        key: const ValueKey('nationality_picker'),
        onTap: () async {
          final selected = await showGemNationalitySheet(
            context,
            selectedIsoCode: selectedIsoCode,
          );
          if (selected != null) {
            onChanged(selected);
          }
        },
        child: InputDecorator(
          decoration: InputDecoration(
            enabledBorder: const OutlineInputBorder(
              borderSide: BorderSide(color: AppColors.inputBorder),
            ),
            border: const OutlineInputBorder(),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            fillColor: AppColors.background,
            filled: false,
          ),
          child: Text(
            selected?.nameEn ?? l10n.profileChooseNationality,
            style: AppTextStyles.fieldText.copyWith(
              color: selected == null
                  ? AppColors.iconMuted
                  : AppColors.textMain,
            ),
          ),
        ),
      ),
    );
  }
}
