import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/gem_countries.dart';
import '../../../l10n/app_localizations.dart';
import '../data/profile_repository.dart';
import 'widgets/personal_info_dialogs.dart';

/// Personal Info screen.
///
/// Shows the loaded profile rows (full name, mobile, nationality, date of
/// birth, plus a read-only email) and edits them one at a time in Figma
/// sheets; every accepted edit goes straight through the profile
/// repository (Cloudflare Worker /auth profile upsert) — there is no local
/// draft state beyond the dialogs.
class PersonalInfoPage extends StatefulWidget {
  const PersonalInfoPage({super.key});

  @override
  State<PersonalInfoPage> createState() => _PersonalInfoPageState();
}

class _PersonalInfoPageState extends State<PersonalInfoPage> {
  bool _loading = true;
  bool _saving = false;
  String? _errorKey;
  UserProfileData? _profile;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    setState(() {
      _loading = true;
      _errorKey = null;
    });
    UserProfileData? profile;
    try {
      profile = await ProfileRepository().load();
    } catch (_) {
      // Firebase or the backend is unavailable (e.g. widget tests); the
      // rows render with empty values instead of failing the screen.
      profile = null;
    }
    if (!mounted) return;
    setState(() {
      _profile = profile;
      _loading = false;
    });
  }

  Future<void> _saveForm(FormFieldData field) async {
    final profile = _profile;
    if (profile == null || _saving) return;
    final l10n = AppLocalizations.of(context)!;

    setState(() {
      _saving = true;
      _errorKey = null;
    });

    final updated = switch (field.field) {
      EditableField.name => profile.copyWith(name: field.value),
      EditableField.nationality =>
        profile.copyWith(nationality: field.value),
      EditableField.dateOfBirth =>
        profile.copyWith(dateOfBirth: field.value),
      EditableField.mobile => profile.copyWith(phone: field.value),
      EditableField.email => profile, // Read-only; never reached.
    };

    try {
      await ProfileRepository().save(
        current: updated,
        name: updated.name,
        phone: _normalizePhone(updated.phone),
        nationality: updated.nationality,
        dateOfBirth: updated.dateOfBirth,
      );
      if (!mounted) return;
      setState(() => _saving = false);
      await _reload();
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.profileSaved)));
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.errorUpdateProfile)));
    }
  }

  String _normalizePhone(String? raw) {
    final trimmed = (raw ?? '').trim();
    if (trimmed.isEmpty) return trimmed;
    return '+${trimmed.replaceAll(RegExp(r'^\+*'), '')}';
  }

  String _isoDisplay(String? iso) {
    final trimmed = iso?.trim() ?? '';
    if (trimmed.isEmpty) return '';
    final locale = Localizations.localeOf(context).toString();
    return countryFromIso(trimmed)?.nameFor(locale) ?? trimmed;
  }

  String _dobDisplay(String? dateKey) {
    final trimmed = dateKey?.trim() ?? '';
    if (trimmed.isEmpty) return '';
    final parsed = DateTime.tryParse(trimmed);
    if (parsed == null) return trimmed;
    final locale = Localizations.localeOf(context).toString();
    try {
      return DateFormat.yMMMMd(locale).format(parsed);
    } catch (_) {
      return DateFormat.yMMMMd('en').format(parsed);
    }
  }

  String _phoneDisplay(String? raw) {
    final trimmed = (raw ?? '').trim();
    if (trimmed.isEmpty) return trimmed;
    return trimmed.startsWith('+') ? trimmed : '+$trimmed';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textMain),
        centerTitle: true,
        title: Text(
          l10n.personalInfoTitle,
          style: const TextStyle(
            fontFamily: AppTextStyles.cairoFontFamily,
            fontWeight: FontWeight.w600,
            fontSize: 18,
            color: AppColors.textMain,
          ),
        ),
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(
                color: AppColors.primary,
                strokeWidth: 2.5,
              ),
            )
          : _buildRows(l10n),
      bottomNavigationBar: _saving
          ? const Padding(
              padding: EdgeInsets.all(16),
              child: Center(
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    color: AppColors.primary,
                    strokeWidth: 2.2,
                  ),
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildRows(AppLocalizations l10n) {
    final profile = _profile;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 32),
      children: [
        _InfoRow(
          label: l10n.nameLabel,
          value: profile?.name ?? '',
          editorTitle: l10n.editNameTitle,
          field: EditableField.name,
          onSave: _saveForm,
        ),
        _InfoRow(
          label: l10n.personalInfoMobile,
          value: _phoneDisplay(profile?.phone),
          editorTitle: l10n.editMobileTitle,
          field: EditableField.mobile,
          onSave: _saveForm,
        ),
        _InfoRow(
          label: l10n.profileNationalityLabel,
          value: _isoDisplay(profile?.nationality),
          editorTitle: l10n.profileChooseNationality,
          field: EditableField.nationality,
          onSave: _saveForm,
          isPicker: true,
        ),
        _InfoRow(
          label: l10n.profileDateOfBirthLabel,
          value: _dobDisplay(profile?.dateOfBirth),
          editorTitle: l10n.profileDateOfBirthLabel,
          field: EditableField.dateOfBirth,
          onSave: _saveForm,
          isPicker: true,
        ),
        _InfoRow(
          label: l10n.emailLabel,
          value: profile?.email ?? '',
          editorTitle: '',
          field: EditableField.email,
          onSave: _saveForm,
          isReadOnly: true,
        ),
        if (_errorKey != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              _errorKey!,
              textAlign: TextAlign.center,
              style: AppTextStyles.fieldText.copyWith(
                color: AppColors.error,
                fontSize: 14,
              ),
            ),
          ),
      ],
    );
  }
}

/// One framed value row with an edit affordance; read-only rows strip the
/// tap target and chevron.
class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
    required this.editorTitle,
    required this.field,
    required this.onSave,
    this.isPicker = false,
    this.isReadOnly = false,
  });

  final String label;
  final String value;
  final String editorTitle;
  final EditableField field;
  final void Function(FormFieldData field) onSave;
  final bool isPicker;
  final bool isReadOnly;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: AppColors.inputBorder),
        ),
        child: InkWell(
          onTap: isReadOnly ? null : () => _openEditor(context),
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Text(
                    label,
                    style: AppTextStyles.fieldPlaceholder.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 3,
                  child: Text(
                    value,
                    textAlign: TextAlign.end,
                    style: AppTextStyles.fieldText,
                  ),
                ),
                if (!isReadOnly) ...[
                  const SizedBox(width: 8),
                  const Icon(
                    Icons.edit_outlined,
                    size: 18,
                    color: AppColors.primary,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openEditor(BuildContext context) async {
    final result = await showProfileEditDialog(
      context,
      field: field,
      title: editorTitle,
      initialValue: value,
      isPicker: isPicker,
    );
    if (result == null) return;
    onSave(result);
  }
}
