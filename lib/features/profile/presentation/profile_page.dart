import 'package:firebase_auth/firebase_auth.dart'
    show FirebaseAuth;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../../core/services/locale_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../l10n/app_localizations.dart';
import '../data/profile_repository.dart';
import 'widgets/profile_option_row.dart';

/// The Profile screen of the Bookings/Profile bottom-navigation tab.
///
/// Layout per the Figma reference: circular back-style avatar with an
/// orange ring, the user name, then framed option rows — Personal Info,
/// Settings, Language, FAQs and a red Log out. Theme, Switch profile,
/// Notifications and My cards are intentionally absent.
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool _loading = true;
  bool _signingOut = false;
  UserProfileData? _profile;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    UserProfileData? profile;
    try {
      profile = await ProfileRepository().load();
    } catch (_) {
      // Firebase or the backend is unavailable (e.g. widget tests); the
      // guest layout renders instead of failing the route.
      profile = null;
    }
    if (!mounted) return;
    setState(() {
      _profile = profile;
      _loading = false;
    });
  }

  void _openPersonalInfo() {
    try {
      context.push(RoutePaths.profilePersonalInfo);
    } catch (_) {
      // Route unavailable (e.g. deep-link edge case); ignore the tap.
    }
  }

  void _openSettings() {
    try {
      context.push(RoutePaths.profileSettings);
    } catch (_) {
      // Route unavailable; ignore the tap.
    }
  }

  void _openFaqs() {
    try {
      context.push(RoutePaths.profileFaqs);
    } catch (_) {
      // Route unavailable; ignore the tap.
    }
  }

  Future<void> _openLanguageSheet() async {
    final l10n = AppLocalizations.of(context)!;
    final current = LocaleService.instance.languageCode;
    final selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.background,
      showDragHandle: true,
      builder: (sheetContext) {
        return SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final code in const <String>['ar', 'en'])
                ListTile(
                  key: ValueKey('language_$code'),
                  title: Text(
                    code == 'ar' ? 'العربية' : 'English',
                    style: AppTextStyles.fieldText.copyWith(
                      color: code == current
                          ? AppColors.primary
                          : AppColors.textMain,
                    ),
                  ),
                  onTap: () => Navigator.of(sheetContext).pop(code),
                ),
            ],
          ),
        );
      },
    );
    if (selected != null && selected != LocaleService.instance.languageCode) {
      await LocaleService.instance.setLanguage(selected);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              selected == 'ar' ? l10n.languageSwitchedAr : l10n.languageSwitchedEn,
            ),
          ),
        );
    }
  }

  Future<void> _confirmLogout() async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          contentPadding: const EdgeInsets.all(24),
          content: Text(
            l10n.logoutConfirmTitle,
            style: AppTextStyles.fieldLabel.copyWith(fontSize: 16),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.cancelBookingNo),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(
                l10n.logoutConfirmYes,
                style: AppTextStyles.fieldText.copyWith(
                  color: AppColors.error,
                ),
              ),
            ),
          ],
        );
      },
    );
    if (confirmed != true || !mounted) return;

    setState(() => _signingOut = true);
    try {
      await FirebaseAuth.instance.signOut();
    } catch (_) {
      // Signing out failed (e.g. network); stop the spinner and keep the
      // state so the user can retry.
      if (mounted) setState(() => _signingOut = false);
      return;
    }
    if (!mounted) return;
    context.go(RoutePaths.home);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Hieroglyphic pattern backdrop shared with Tickets/Home.
          Positioned.fill(
            child: IgnorePointer(
              child: Opacity(
                opacity: 0.06,
                child: Image.asset(
                  'assets/images/gem_background_pattern.png',
                  fit: BoxFit.cover,
                  filterQuality: FilterQuality.high,
                  excludeFromSemantics: true,
                ),
              ),
            ),
          ),
          SafeArea(
            child: _loading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.primary,
                      strokeWidth: 2.5,
                    ),
                  )
                : _buildContent(l10n),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(AppLocalizations l10n) {
    final signedIn = _profile != null;
    final String name;
    final String? photoUrl;
    if (signedIn) {
      name = (_profile!.name?.trim().isNotEmpty ?? false)
          ? _profile!.name!.trim()
          : (_profile!.email ?? l10n.profileGuestName);
      photoUrl = _profile!.photoUrl;
    } else {
      name = l10n.profileGuestName;
      photoUrl = null;
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 104,
              height: 104,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.primary, width: 2),
              ),
              padding: const EdgeInsets.all(2),
              child: CircleAvatar(
                key: const ValueKey('profile_avatar'),
                backgroundImage: (photoUrl != null && photoUrl.isNotEmpty)
                    ? NetworkImage(photoUrl)
                    : const AssetImage(
                        'assets/images/gem_app_icon.png',
                      ) as ImageProvider,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            name,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: AppTextStyles.cairoFontFamily,
              fontWeight: FontWeight.w500,
              fontSize: 20,
              height: 30 / 20,
              letterSpacing: -0.019 * 20,
              color: AppColors.textMain,
            ),
          ),
          const SizedBox(height: 32),
          if (!signedIn) ...[
            Text(
              l10n.profileGuestPrompt,
              textAlign: TextAlign.center,
              style: AppTextStyles.fieldPlaceholder,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.go(RoutePaths.signIn),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.onPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Text(l10n.profileSignInButton),
            ),
          ] else ...[
            ProfileOptionRow(
              icon: Icons.person_outline,
              label: l10n.profilePersonalInfo,
              onTap: _openPersonalInfo,
            ),
            ProfileOptionRow(
              icon: Icons.settings_outlined,
              label: l10n.profileSettings,
              onTap: _openSettings,
            ),
            ProfileOptionRow(
              icon: Icons.language_outlined,
              label: l10n.profileLanguage,
              onTap: _openLanguageSheet,
            ),
            ProfileOptionRow(
              icon: Icons.help_outline,
              label: l10n.profileFaqs,
              onTap: _openFaqs,
            ),
            _signingOut
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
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
                : ProfileOptionRow(
                    icon: Icons.logout,
                    label: l10n.logoutLabel,
                    onTap: _confirmLogout,
                    labelColor: AppColors.error,
                  ),
          ],
        ],
      ),
    );
  }
}
