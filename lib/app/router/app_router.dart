import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/cubit/forgot_password_cubit.dart';
import '../../features/auth/presentation/cubit/sign_in_cubit.dart';
import '../../features/auth/presentation/cubit/sign_up_cubit.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/auth/presentation/screens/sign_in_screen.dart';
import '../../features/auth/presentation/screens/sign_up_screen.dart';
import '../../features/home/presentation/home_placeholder_page.dart';
import '../../features/home/presentation/home_shell_page.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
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
  static const String diagnostics = '/diagnostics';
}

/// Builds the application router.
///
/// Splash and Onboarding are preserved and navigate through their existing
/// `onFinished` callbacks.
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
      GoRoute(
        path: RoutePaths.home,
        builder: (context, state) => const HomeShellPage(),
      ),
      GoRoute(
        path: RoutePaths.diagnostics,
        builder: (context, state) =>
            GoogleSignInTestPage(googleInitError: googleInitError),
      ),
    ],
  );
}
