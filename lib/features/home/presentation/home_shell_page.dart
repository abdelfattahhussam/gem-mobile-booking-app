import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../booking/presentation/booking_checkout_page.dart';
import '../../booking/services/booking_api_service.dart';
import 'home_page.dart';
import 'widgets/gem_bottom_nav_bar.dart';

/// Top-level shell managing bottom navigation across Home, Explore, Scan QR,
/// Booking, and Profile destinations.
class HomeShellPage extends StatefulWidget {
  const HomeShellPage({super.key, this.initialIndex = 0});

  final int initialIndex;

  @override
  State<HomeShellPage> createState() => _HomeShellPageState();
}

class _HomeShellPageState extends State<HomeShellPage> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  void _onTabSelected(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  void _openBookingCheckout() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BookingCheckoutPage(
          apiService: BookingApiService(
            dio: Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 10),
                receiveTimeout: const Duration(seconds: 10),
              ),
            ),
            baseUrl: 'http://127.0.0.1:8787',
            tokenProvider: () async {
              try {
                return await FirebaseAuth.instance.currentUser?.getIdToken(true);
              } catch (_) {
                return null;
              }
            },
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: IndexedStack(
        index: _currentIndex,
        children: [
          // Tab 0: Home
          HomePage(
            onBookTour: () => _onTabSelected(3),
            onGuidedTourTicket: () => _onTabSelected(3),
            onAdmissionTicket: () => _onTabSelected(3),
            onSeeAllGallery: () => _onTabSelected(1),
            onSeeAllArticles: () => _onTabSelected(1),
          ),

          // Tab 1: Explore
          const _ExploreTab(),

          // Tab 2: Scan QR
          const _ScanQrTab(),

          // Tab 3: Booking
          _BookingTab(onOpenCheckout: _openBookingCheckout),

          // Tab 4: Profile
          const _ProfileTab(),
        ],
      ),
      bottomNavigationBar: GemBottomNavBar(
        currentIndex: _currentIndex,
        onTap: _onTabSelected,
      ),
    );
  }
}

class _ExploreTab extends StatelessWidget {
  const _ExploreTab();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Explore GEM',
          style: TextStyle(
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
            children: const [
              Icon(Icons.explore_outlined, size: 56, color: AppColors.primary),
              SizedBox(height: 16),
              Text(
                'Explore the Museum',
                style: TextStyle(
                  fontFamily: AppTextStyles.cairoFontFamily,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textMain,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Interactive maps and artifact guides are coming soon.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: AppTextStyles.cairoFontFamily,
                  fontSize: 13,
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

class _ScanQrTab extends StatelessWidget {
  const _ScanQrTab();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Scan QR Code',
          style: TextStyle(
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
            children: const [
              Icon(Icons.qr_code_scanner, size: 56, color: AppColors.primary),
              SizedBox(height: 16),
              Text(
                'Artifact & Entry Scanner',
                style: TextStyle(
                  fontFamily: AppTextStyles.cairoFontFamily,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textMain,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Scan QR codes beside museum exhibits or on tickets.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: AppTextStyles.cairoFontFamily,
                  fontSize: 13,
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

class _BookingTab extends StatelessWidget {
  const _BookingTab({required this.onOpenCheckout});

  final VoidCallback onOpenCheckout;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Booking',
          style: TextStyle(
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
                Icons.confirmation_num_outlined,
                size: 56,
                color: AppColors.primary,
              ),
              const SizedBox(height: 16),
              const Text(
                'Museum Tickets & Tours',
                style: TextStyle(
                  fontFamily: AppTextStyles.cairoFontFamily,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textMain,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Select your visit date, choose tickets, and complete secure checkout.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: AppTextStyles.cairoFontFamily,
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                height: 46,
                child: ElevatedButton.icon(
                  onPressed: onOpenCheckout,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                  ),
                  icon: const Icon(Icons.payment, size: 20),
                  label: const Text(
                    'Book Tickets & Checkout',
                    style: TextStyle(
                      fontFamily: AppTextStyles.cairoFontFamily,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileTab extends StatelessWidget {
  const _ProfileTab();

  @override
  Widget build(BuildContext context) {
    String? userIdentifier;
    try {
      final user = FirebaseAuth.instance.currentUser;
      userIdentifier = user?.email ?? user?.phoneNumber;
    } catch (_) {
      userIdentifier = null;
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Profile',
          style: TextStyle(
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
              const Icon(Icons.person_outline, size: 56, color: AppColors.primary),
              const SizedBox(height: 16),
              Text(
                userIdentifier ?? 'Guest Visitor',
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
                    ? 'Logged in to GEM'
                    : 'Sign in to access your tickets and saved favorites.',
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
                        // In standalone widget tests without GoRouter in context.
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
                    child: const Text(
                      'Sign In / Register',
                      style: TextStyle(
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
