import 'package:flutter/material.dart';

import 'static_info_scaffold.dart';

/// Privacy policy placeholder page (demo content wired for both locales).
class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = staticL10n(context);
    return StaticInfoScaffold(
      title: l10n.privacyPolicyTitle,
      children: [
        Text(l10n.privacyPolicyBody, style: staticBodyStyle(context)),
      ],
    );
  }
}
