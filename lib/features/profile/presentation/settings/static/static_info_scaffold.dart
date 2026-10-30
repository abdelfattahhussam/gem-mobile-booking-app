import 'package:flutter/material.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../l10n/app_localizations.dart';

/// Shared scaffold for the Settings sub-pages (privacy policy, terms,
/// about, contact): standard AppBar + scrollable simple content.
class StaticInfoScaffold extends StatelessWidget {
  const StaticInfoScaffold({
    super.key,
    required this.title,
    required this.children,
  });

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textMain),
        centerTitle: true,
        title: Text(
          title,
          style: const TextStyle(
            fontFamily: AppTextStyles.cairoFontFamily,
            fontWeight: FontWeight.w600,
            fontSize: 18,
            color: AppColors.textMain,
          ),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) const SizedBox(height: 12),
              children[i],
            ],
          ],
        ),
      ),
    );
  }
}

/// Consistent body text style for static pages.
TextStyle staticBodyStyle(BuildContext context) {
  final isArabic =
      Localizations.localeOf(context).languageCode.toLowerCase() == 'ar';
  return AppTextStyles.fieldText.copyWith(
    fontFamily: isArabic
        ? AppTextStyles.cairoFontFamily
        : AppTextStyles.cairoFontFamily,
    fontSize: 15,
    height: 1.6,
  );
}

/// Convenience accessor so sub-pages can keep one import.
AppLocalizations staticL10n(BuildContext context) =>
    AppLocalizations.of(context)!;

const Color staticAccent = AppColors.primary;
const Color staticMuted = AppColors.textSecondary;
