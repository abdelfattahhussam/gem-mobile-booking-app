import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../l10n/app_localizations.dart';

/// Placeholder destination for the Profile bottom navigation route.
class ProfilePlaceholderPage extends StatelessWidget {
  const ProfilePlaceholderPage({super.key});

  String? _userIdentifier() {
    try {
      final user = FirebaseAuth.instance.currentUser;
      return user?.email ?? user?.phoneNumber;
    } catch (_) {
      // Firebase is not available (e.g. widget tests).
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final userIdentifier = _userIdentifier();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          l10n.profileTitle,
          style: const TextStyle(
            fontFamily: AppTextStyles.cairoFontFamily,
            fontWeight: FontWeight.w700,
            color: AppColors.textMain,
          ),
        ),
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: true,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.person_outline,
                size: 56,
                color: AppColors.primary,
              ),
              const SizedBox(height: 16),
              Text(
                userIdentifier ?? l10n.profileGuestName,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: AppTextStyles.cairoFontFamily,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textMain,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                userIdentifier != null
                    ? l10n.profileSignedIn
                    : l10n.profileGuestPrompt,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: AppTextStyles.cairoFontFamily,
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
              if (userIdentifier == null) ...[
                const SizedBox(height: 24),
                SizedBox(
                  height: 44,
                  child: ElevatedButton(
                    onPressed: () {
                      try {
                        context.go(RoutePaths.signIn);
                      } catch (_) {
                        // In standalone widget tests without GoRouter.
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(22),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 28),
                    ),
                    child: Text(
                      l10n.profileSignInButton,
                      style: const TextStyle(
                        fontFamily: AppTextStyles.cairoFontFamily,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
