import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_text_styles.dart';
import 'static_info_scaffold.dart';

/// Contact-support page: shows the fixed mailbox with a copy button and a
/// mailto launch. The address matches the build's configured DSN hint
/// (placeholder mailbox in the current environment).
class ContactSupportPage extends StatelessWidget {
  const ContactSupportPage({super.key});

  static const String supportEmail = 'support@gem.example.com';

  Future<void> _copy(BuildContext context) async {
    await Clipboard.setData(const ClipboardData(text: supportEmail));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(staticL10n(context).contactSupportCopied)),
      );
  }

  Future<void> _openMailApp(BuildContext context) async {
    final uri = Uri(
      scheme: 'mailto',
      path: supportEmail,
      query: 'subject=${Uri.encodeComponent('GEM Support')}',
    );
    final launched = await canLaunchUrl(uri);
    if (launched) {
      await launchUrl(uri);
      return;
    }
    if (!context.mounted) return;
    await _copy(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = staticL10n(context);
    return StaticInfoScaffold(
      title: l10n.contactSupportTitle,
      children: [
        Text(l10n.contactSupportIntro, style: staticBodyStyle(context)),
        const SizedBox(height: 20),
        Material(
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: AppColors.inputBorder),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                const Icon(
                  Icons.mail_outline,
                  size: 22,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    supportEmail,
                    style: AppTextStyles.fieldText,
                  ),
                ),
                TextButton(
                  onPressed: () => _openMailApp(context),
                  child: Text(
                    l10n.contactSupportOpenMail,
                    style: AppTextStyles.fieldText.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: () => _copy(context),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.primary,
            side: const BorderSide(color: AppColors.inputBorder),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          child: Text(l10n.contactSupportCopyButton),
        ),
      ],
    );
  }
}
