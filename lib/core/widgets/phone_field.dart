import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text_styles.dart';
import '../utils/country_data.dart';
import '../utils/english_digits_formatter.dart';
import '../utils/phone_utils.dart';
import 'glass_input.dart';
import 'labeled_field.dart';

/// Labeled phone input combining a country-code selector and a national
/// number field. Field content is always forced to ASCII digits and LTR.
class PhoneField extends StatefulWidget {
  const PhoneField({
    super.key,
    required this.label,
    this.nationalController,
    this.focusNode,
    this.initialCountry = CountryData.egypt,
    this.onCountryChanged,
    this.onChanged,
    this.onSubmitted,
    this.textInputAction,
    this.helperText,
    this.errorText,
    this.enabled = true,
  });

  final String label;
  final TextEditingController? nationalController;
  final FocusNode? focusNode;
  final CountryEntry initialCountry;
  final ValueChanged<CountryEntry>? onCountryChanged;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextInputAction? textInputAction;
  final String? helperText;
  final String? errorText;
  final bool enabled;

  @override
  State<PhoneField> createState() => _PhoneFieldState();
}

class _PhoneFieldState extends State<PhoneField> {
  late CountryEntry _country = widget.initialCountry;
  late final FocusNode _focusNode = widget.focusNode ?? FocusNode();
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_handleFocusChange);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_handleFocusChange);
    if (widget.focusNode == null) {
      _focusNode.dispose();
    }
    super.dispose();
  }

  void _handleFocusChange() {
    if (_isFocused == _focusNode.hasFocus) {
      return;
    }
    setState(() {
      _isFocused = _focusNode.hasFocus;
    });
  }

  Future<void> _openCountrySheet() async {
    final selected = await showModalBottomSheet<CountryEntry>(
      context: context,
      backgroundColor: AppColors.background,
      showDragHandle: true,
      builder: (sheetContext) {
        return SafeArea(
          top: false,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: CountryData.all.length,
            itemBuilder: (context, index) {
              final country = CountryData.all[index];
              final locale = Localizations.localeOf(context).toString();
              final isSelected = country.isoCode == _country.isoCode;
              return ListTile(
                title: Text(
                  country.nameFor(locale),
                  style: AppTextStyles.fieldText.copyWith(
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.textMain,
                  ),
                ),
                trailing: Text(
                  '+${country.dialCode}',
                  style: AppTextStyles.fieldPlaceholder,
                ),
                onTap: () => Navigator.of(sheetContext).pop(country),
              );
            },
          ),
        );
      },
    );

    if (selected == null || !mounted) {
      return;
    }
    setState(() {
      _country = selected;
    });
    widget.onCountryChanged?.call(selected);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return LabeledField(
      label: widget.label,
      helperText: widget.helperText,
      errorText: widget.errorText,
      child: GlassInput(
        isFocused: _isFocused,
        hasError: widget.errorText != null,
        child: Row(
          children: [
            GestureDetector(
              key: const Key('phone_country_selector'),
              behavior: HitTestBehavior.opaque,
              onTap: widget.enabled ? _openCountrySheet : null,
              child: Semantics(
                button: true,
                label: l10n.selectCountry,
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(
                    start: AppDimens.countryPaddingStart,
                    end: AppDimens.countryPaddingEnd,
                    top: AppDimens.countryPaddingTop,
                    bottom: AppDimens.countryPaddingBottom,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _country.isoCode,
                        style: AppTextStyles.fieldText,
                      ),
                      const SizedBox(width: AppDimens.countryInnerGap),
                      SvgPicture.asset(
                        'assets/icons/chevron-down.svg',
                        width: 16,
                        height: 16,
                        excludeFromSemantics: true,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: TextField(
                  controller: widget.nationalController,
                  focusNode: _focusNode,
                  enabled: widget.enabled,
                  keyboardType: TextInputType.phone,
                  inputFormatters: [
                    EnglishDigitsFormatter(),
                    LengthLimitingTextInputFormatter(15),
                  ],
                  textInputAction: widget.textInputAction,
                  autofillHints: const [AutofillHints.telephoneNumber],
                  onChanged: widget.onChanged,
                  onSubmitted: widget.onSubmitted,
                  style: AppTextStyles.fieldText,
                  cursorColor: AppColors.textMain,
                  decoration: InputDecoration(
                    isDense: true,
                    isCollapsed: true,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    errorBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    filled: false,
                    contentPadding: EdgeInsets.zero,
                    hintText: PhoneUtils.hintFor(_country.dialCode),
                    hintStyle: AppTextStyles.fieldPlaceholder,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
