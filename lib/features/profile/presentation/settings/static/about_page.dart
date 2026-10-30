import 'package:flutter/material.dart';

import '../../../../../core/theme/app_text_styles.dart';
import 'static_info_scaffold.dart';

/// About GEM page showing the app version. Reads `--dart-define=APP_VERSION`
/// when the build supplies it, defaulting to 1.0.0; no package-info plugin
/// is added.
class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  static const String _appVersion = String.fromEnvironment(
    'APP_VERSION',
    defaultValue: '1.0.0',
  );

  @override
  Widget build(BuildContext context) {
    final l10n = staticL10n(context);
    return StaticInfoScaffold(
      title: l10n.aboutTitle,
      children: [
        Text(l10n.aboutBody, style: staticBodyStyle(context)),
        const SizedBox(height: 16),
        Text(
          '${l10n.aboutVersionLabel}: $_appVersion',
          style: AppTextStyles.fieldText.copyWith(
            color: staticMuted,
            fontSize: 14,
          ),
        ),
      ],
    );
  }
}
