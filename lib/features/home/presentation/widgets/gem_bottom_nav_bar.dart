import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../l10n/app_localizations.dart';

/// Fixed bottom navigation bar for the GEM app matching the Figma visual design.
///
/// Destinations are laid out with the ambient text direction, so the bar
/// follows the selected application locale (LTR for English, RTL for Arabic).
class GemBottomNavBar extends StatelessWidget {
  const GemBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 16,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // 0: Home
              _HomeNavItem(
                label: l10n.navHome,
                isSelected: currentIndex == 0,
                onTap: () => onTap(0),
              ),

              // 1: Explore
              _NavItem(
                icon: SvgPicture.asset(
                  'assets/icons/home/navigation/explore.svg',
                  width: 22,
                  height: 22,
                  colorFilter: ColorFilter.mode(
                    currentIndex == 1
                        ? AppColors.primary
                        : AppColors.textSecondary,
                    BlendMode.srcIn,
                  ),
                ),
                label: l10n.navExplore,
                isSelected: currentIndex == 1,
                onTap: () => onTap(1),
              ),

              // 2: Scan QR
              _NavItem(
                icon: Image.asset(
                  'assets/icons/home/navigation/scan_qr.png',
                  width: 22,
                  height: 22,
                  color: currentIndex == 2
                      ? AppColors.primary
                      : AppColors.textSecondary,
                  excludeFromSemantics: true,
                ),
                label: l10n.navScan,
                isSelected: currentIndex == 2,
                onTap: () => onTap(2),
              ),

              // 3: Booking
              _NavItem(
                icon: Image.asset(
                  'assets/icons/home/navigation/booking.png',
                  width: 22,
                  height: 22,
                  color: currentIndex == 3
                      ? AppColors.primary
                      : AppColors.textSecondary,
                  excludeFromSemantics: true,
                ),
                label: l10n.navBooking,
                isSelected: currentIndex == 3,
                onTap: () => onTap(3),
              ),

              // 4: Profile
              _NavItem(
                icon: Image.asset(
                  'assets/icons/home/navigation/profile.png',
                  width: 22,
                  height: 22,
                  color: currentIndex == 4
                      ? AppColors.primary
                      : AppColors.textSecondary,
                  excludeFromSemantics: true,
                ),
                label: l10n.navProfile,
                isSelected: currentIndex == 4,
                onTap: () => onTap(4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeNavItem extends StatelessWidget {
  const _HomeNavItem({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 60,
        height: 64,
        child: Center(
          child: isSelected
              ? Container(
                  width: 44,
                  height: 44,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Image.asset(
                      'assets/icons/home/navigation/home_active.png',
                      width: 22,
                      height: 22,
                      color: Colors.white,
                      excludeFromSemantics: true,
                    ),
                  ),
                )
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      'assets/icons/home/navigation/home_active.png',
                      width: 22,
                      height: 22,
                      color: AppColors.textSecondary,
                      excludeFromSemantics: true,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      label,
                      style: const TextStyle(
                        fontFamily: AppTextStyles.cairoFontFamily,
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final Widget icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 60,
        height: 64,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            icon,
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontFamily: AppTextStyles.cairoFontFamily,
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: isSelected ? AppColors.primary : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
