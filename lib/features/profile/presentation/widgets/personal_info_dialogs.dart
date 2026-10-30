import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/widgets/nationality_picker_field.dart';
import '../../../booking/presentation/widgets/booking_calendar_sheet.dart';

/// Which single field one of the Personal Info editors edits.
enum EditableField { name, mobile, nationality, dateOfBirth, email }

/// The accepted result of a Personal Info editor: the edited field plus
/// the raw value to persist.
class FormFieldData {
  const FormFieldData({required this.field, required this.value});

  final EditableField field;
  final String value;
}

/// Opens the matching editor for [field].
///
/// [isPicker] marks nationality/date-of-birth, which reuse the sheet and
/// calendar instead of a text dialog. Returning `null` means the user
/// dismissed the editor with nothing to save.
Future<FormFieldData?> showProfileEditDialog(
  BuildContext context, {
  required EditableField field,
  required String title,
  required String initialValue,
  required bool isPicker,
}) {
  if (isPicker && field == EditableField.nationality) {
    return _pickNationality(context, field: field, initialIso: initialValue);
  }
  if (isPicker && field == EditableField.dateOfBirth) {
    return _pickDateOfBirth(context, field: field, initialDateKey: _parseToKey(initialValue));
  }
  if (isReadOnlyField(field)) {
    // Read-only rows (email) never open an editor.
    return Future<FormFieldData?>.value(null);
  }
  return _openTextFieldDialog(
    context,
    field: field,
    title: title,
    initialValue: initialValue,
  );
}

bool isReadOnlyField(EditableField field) => field == EditableField.email;

Future<FormFieldData?> _pickNationality(
  BuildContext context, {
  required EditableField field,
  required String initialIso,
}) async {
  final selected = await showGemNationalitySheet(
    context,
    selectedIsoCode: initialIso,
  );
  if (selected == null) return null;
  return FormFieldData(field: field, value: selected.isoCode);
}

Future<FormFieldData?> _pickDateOfBirth(
  BuildContext context, {
  required EditableField field,
  required String initialDateKey,
}) async {
  final picked = await showBookingCalendarDialog(
    context,
    availableDateKeys: const <String>{},
    selectedDateKey: initialDateKey,
    birthMode: true,
  );
  if (picked == null) return null;
  return FormFieldData(field: field, value: picked);
}

String _parseToKey(String display) {
  // Row values are localized; the calendar wants a YYYY-MM-DD key. Parsed
  // dates already round-trip, free-text is passed through untouched.
  return display;
}

Future<FormFieldData?> _openTextFieldDialog(
  BuildContext context, {
  required EditableField field,
  required String title,
  required String initialValue,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final controller = TextEditingController(text: initialValue);
  final formKey = GlobalKey<FormState>();
  final focusNode = FocusNode();
  bool isSubmitting = false;

  final result = await showDialog<FormFieldData>(
    context: context,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (dialogContext, setState) {
          Future<void> submit() async {
            final valid = formKey.currentState?.validate() ?? false;
            if (!valid || isSubmitting) return;
            isSubmitting = true;
            // The desktop-visible spinner is immediate; the dialog closes
            // in the same frame as the first save attempt.
            setState(() {});
            Navigator.of(dialogContext).pop(
              FormFieldData(field: field, value: controller.text.trim()),
            );
          }

          return AlertDialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Text(
              title,
              style: AppTextStyles.fieldLabel.copyWith(fontSize: 16),
            ),
            contentPadding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
            content: Theme(
              data: Theme.of(dialogContext)
                  .copyWith(colorScheme: Theme.of(dialogContext).colorScheme),
              child: Form(
                key: formKey,
                autovalidateMode: AutovalidateMode.disabled,
                child: TextFormField(
                  key: ValueKey('edit_${field.name}'),
                  controller: controller,
                  focusNode: focusNode,
                  autofocus: true,
                  keyboardType: field == EditableField.mobile
                      ? TextInputType.phone
                      : TextInputType.text,
                  style: AppTextStyles.fieldText,
                  decoration: InputDecoration(
                    border: const OutlineInputBorder(),
                    enabledBorder: const OutlineInputBorder(
                      borderSide: BorderSide(color: AppColors.inputBorder),
                    ),
                    labelText: field == EditableField.mobile
                        ? l10n.personalInfoMobile
                        : field == EditableField.name
                            ? l10n.nameLabel
                            : '',
                  ),
                  validator: (value) {
                    final trimmed = (value ?? '').trim();
                    if (trimmed.isEmpty) {
                      return field == EditableField.mobile
                          ? l10n.errorPhoneRequired
                          : l10n.errorNameRequired;
                    }
                    if (field == EditableField.mobile) {
                      final digits =
                          trimmed.replaceAll(RegExp(r'[\s()-]'), '');
                      final withoutPrefix = digits.startsWith('+')
                          ? digits.substring(1)
                          : digits;
                      if (!RegExp(r'^\d{6,15}$').hasMatch(withoutPrefix)) {
                        return l10n.errorPhoneInvalid;
                      }
                    }
                    return null;
                  },
                  onFieldSubmitted: (_) => submit(),
                ),
              ),
            ),
            actionsAlignment: MainAxisAlignment.end,
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: Text(l10n.cancelLabel),
              ),
              TextButton(
                onPressed: submit,
                child: Text(
                  l10n.saveButton,
                  style: AppTextStyles.fieldText.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          );
        },
      );
    },
  );
  focusNode.dispose();
  controller.dispose();
  return result;
}
