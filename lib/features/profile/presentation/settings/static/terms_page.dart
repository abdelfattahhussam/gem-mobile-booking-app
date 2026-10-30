import 'package:flutter/material.dart';

import 'static_info_scaffold.dart';

/// Terms of service placeholder page (demo content wired for both locales).
class TermsPage extends StatelessWidget {
  const TermsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = staticL10n(context);
    return StaticInfoScaffold(
      title: l10n.termsTitle,
      children: [
        Text(l10n.termsBody, style: staticBodyStyle(context)),
      ],
    );
  }
}
