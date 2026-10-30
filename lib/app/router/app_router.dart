import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/cubit/forgot_password_cubit.dart';
import '../../features/auth/presentation/cubit/sign_in_cubit.dart';
import '../../features/auth/presentation/cubit/sign_up_cubit.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/auth/presentation/screens/sign_in_screen.dart';
import '../../features/auth/presentation/screens/sign_up_screen.dart';
import '../../features/booking/presentation/booking_checkout_page.dart';
import '../../features/booking/services/booking_api_service.dart';
import '../../features/home/data/user_ticket.dart';
import '../../features/home/presentation/article_details_page.dart';
import '../../features/home/presentation/articles_page.dart';
import '../../features/home/presentation/explore_placeholder_page.dart';
import '../../features/home/presentation/gallery_page.dart';
import '../../features/home/presentation/gallery_viewer_page.dart';
import '../../features/home/presentation/home_page.dart';
import '../../features/home/presentation/home_placeholder_page.dart';
import '../../features/home/presentation/home_shell_page.dart';
import '../../features/home/presentation/scan_qr_placeholder_page.dart';
import '../../features/home/presentation/ticket_details_page.dart';
import '../../features/home/presentation/tickets_page.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/profile/presentation/faqs_page.dart';
import '../../features/profile/presentation/personal_info_page.dart';
import '../../features/profile/presentation/profile_page.dart';
import '../../features/profile/presentation/settings/password/change_password_page.dart';
import '../../features/profile/presentation/settings/settings_page.dart';
import '../../features/profile/presentation/settings/static/about_page.dart';
import '../../features/profile/presentation/settings/static/contact_support_page.dart';
import '../../features/profile/presentation/settings/static/privacy_policy_page.dart';
import '../../features/profile/presentation/settings/static/terms_page.dart';
import '../../features/splash/presentation/splash_screen.dart';
import '../di/service_locator.dart';

/// Application route paths.
abstract final class RoutePaths {
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String signIn = '/signin';
  static const String signUp = '/signup';
  static const String forgotPassword = '/forgot-password';
  static const String home = '/home';
  static const String explore = '/explore';
  static const String scan = '/scan';
  static const String booking = '/booking';
  static const String bookingCheckout = '/booking/checkout';
  static const String profile = '/profile';
  static const String gallery = '/gallery';
  static const String galleryViewer = '/gallery/viewer';
  static const String articles = '/articles';
  static const String articleDetails = '/articles/:id';
  static const String ticketDetails = '/tickets/:id';
  static const String diagnostics = '/diagnostics';

  static const String profilePersonalInfo = '/profile/personal-info';
  static const String profileSettings = '/profile/settings';
  static const String profileSettingsPassword = '/profile/settings/password';
  static const String profileSettingsPrivacy = '/profile/settings/privacy';
  static const String profileSettingsTerms = '/profile/settings/terms';
  static const String profileSettingsAbout = '/profile/settings/about';
  static const String profileSettingsContact = '/profile/settings/contact';
  static const String profileFaqs = '/profile/faqs';
}

/// Builds the profile sub-tree routes (sub-routes of the bottom-nav
/// profile tab so the back stack reads naturally from /profile).
List<GoRoute> buildProfileSubroutes() => [
      GoRoute(
        path: RoutePaths.profilePersonalInfo,
        name: 'profile-personal-info',
        pageBuilder: (context, state) => _FadePage(
          key: state.pageKey,
          child: const PersonalInfoPage(),
        ),
      ),
      GoRoute(
        path: RoutePaths.profileSettings,
        name: 'profile-settings',
        pageBuilder: (context, state) => _FadePage(
          key: state.pageKey,
          child: const SettingsPage(),
        ),
      ),
      GoRoute(
        path: RoutePaths.profileSettingsPassword,
        name: 'profile-settings-password',
        pageBuilder: (context, state) => _FadePage(
          key: state.pageKey,
          child: const ChangePasswordPage(),
        ),
      ),
      GoRoute(
        path: RoutePaths.profileSettingsPrivacy,
        name: 'profile-settings-privacy',
        pageBuilder: (context, state) => _FadePage(
          key: state.pageKey,
          child: const PrivacyPolicyPage(),
        ),
      ),
      GoRoute(
        path: RoutePaths.profileSettingsTerms,
        name: 'profile-settings-terms',
        pageBuilder: (context, state) => _FadePage(
          key: state.pageKey,
          child: const TermsPage(),
        ),
      ),
      GoRoute(
        path: RoutePaths.profileSettingsAbout,
        name: 'profile-settings-about',
        pageBuilder: (context, state) => _FadePage(
          key: state.pageKey,
          child: const AboutPage(),
        ),
      ),
      GoRoute(
        path: RoutePaths.profileSettingsContact,
        name: 'profile-settings-contact',
        pageBuilder: (context, state) => _FadePage(
          key: state.pageKey,
          child: const ContactSupportPage(),
        ),
      ),
      GoRoute(
        path: RoutePaths.profileFaqs,
        name: 'profile-faqs',
        pageBuilder: (context, state) => _FadePage(
          key: state.pageKey,
          child: const FaqsPage(),
        ),
      ),
    ];

/// Plain platform page wrapper used by the profile sub-routes.
class _FadePage<T> extends MaterialPage<T> {
  const _FadePage({
    required super.key,
    required super.child,
  }) : super(name: null, arguments: null);
}

/// Builds the existing regular ticket booking checkout flow.
///
/// Uses the same service wiring (local worker base URL + Firebase ID token)
/// that the Home screen previously used inline, so checkout behaviour is
/// unchanged. When a [BookingApiService] is registered in the service
/// locator (production DI or tests) that instance is reused instead.
BookingCheckoutPage buildBookingCheckoutPage() {
  if (getIt.isRegistered<BookingApiService>()) {
    return BookingCheckoutPage(apiService: getIt<BookingApiService>());
  }

  return BookingCheckoutPage(
    apiService: BookingApiService(
      dio: Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
        ),
      ),
      tokenProvider: () async {
        try {
          return await FirebaseAuth.instance.currentUser?.getIdToken(true);
        } catch (_) {
          return null;
        }
      },
    ),
  );
}

/// Builds the application router.
///
/// Splash and Onboarding are preserved and navigate through their existing
/// `onFinished` callbacks.
///
/// The five bottom navigation destinations each own a separate route inside
/// a router shell; gallery, articles and ticket details are pushed routes
/// with working back navigation.
GoRouter createAppRouter({String? googleInitError}) {
  return GoRouter(
    initialLocation: RoutePaths.splash,
    routes: [
      GoRoute(
        path: RoutePaths.splash,
        builder: (context, state) => SplashScreen(
          onFinished: () => GoRouter.of(context).go(RoutePaths.onboarding),
        ),
      ),
      GoRoute(
        path: RoutePaths.onboarding,
        builder: (context, state) => OnboardingScreen(
          onFinished: () => GoRouter.of(context).go(RoutePaths.signIn),
        ),
      ),
      GoRoute(
        path: RoutePaths.signIn,
        builder: (context, state) => BlocProvider(
          create: (_) => SignInCubit(repository: getIt()),
          child: const SignInScreen(),
        ),
      ),
      GoRoute(
        path: RoutePaths.signUp,
        builder: (context, state) => BlocProvider(
          create: (_) => SignUpCubit(repository: getIt()),
          child: const SignUpScreen(),
        ),
      ),
      GoRoute(
        path: RoutePaths.forgotPassword,
        builder: (context, state) => BlocProvider(
          create: (_) => ForgotPasswordCubit(repository: getIt()),
          child: const ForgotPasswordScreen(),
        ),
      ),

      // Bottom navigation shell: every destination is its own route.
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            HomeShellPage(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RoutePaths.home,
                builder: (context, state) => const HomePage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RoutePaths.explore,
                builder: (context, state) => const ExplorePlaceholderPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RoutePaths.scan,
                builder: (context, state) => const ScanQrPlaceholderPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                // The Bookings tab shows the user's confirmed Tickets screen
                // (Figma Tickets design); creating a new booking stays on
                // the Home screen buttons (/booking/checkout).
                path: RoutePaths.booking,
                builder: (context, state) => const TicketsPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RoutePaths.profile,
                builder: (context, state) => const ProfilePage(),
                // Sub-pages of the profile tab (Personal info, Settings,
                // FAQs and settings children).
                routes: buildProfileSubroutes(),
              ),
            ],
          ),
        ],
      ),

      // Regular booking flow, also reachable as a pushed page from Home.
      GoRoute(
        path: RoutePaths.bookingCheckout,
        builder: (context, state) => buildBookingCheckoutPage(),
      ),

      // Gallery listing and full-screen image viewer.
      GoRoute(
        path: RoutePaths.gallery,
        builder: (context, state) => const GalleryPage(),
      ),
      GoRoute(
        path: RoutePaths.galleryViewer,
        builder: (context, state) {
          final rawIndex = int.tryParse(
            state.uri.queryParameters['index'] ?? '',
          );
          return GalleryViewerPage(initialIndex: rawIndex ?? 0);
        },
      ),

      // Articles listing and details.
      GoRoute(
        path: RoutePaths.articles,
        builder: (context, state) => const ArticlesPage(),
      ),
      GoRoute(
        path: RoutePaths.articleDetails,
        builder: (context, state) => ArticleDetailsPage(
          articleId: state.pathParameters['id'] ?? '',
        ),
      ),

      // Real ticket details.
      GoRoute(
        path: RoutePaths.ticketDetails,
        builder: (context, state) {
          final extra = state.extra;
          return TicketDetailsPage(
            ticketId: state.pathParameters['id'],
            ticket: extra is UserTicket ? extra : null,
          );
        },
      ),

      GoRoute(
        path: RoutePaths.diagnostics,
        builder: (context, state) =>
            GoogleSignInTestPage(googleInitError: googleInitError),
      ),
    ],
  );
}
