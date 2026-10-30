import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'app/di/service_locator.dart';
import 'app/router/app_router.dart';
import 'core/services/locale_service.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/presentation/cubit/auth_cubit.dart';
import 'firebase_options.dart';
import 'l10n/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  String? googleInitError;
  try {
    await GoogleSignIn.instance.initialize();
  } catch (error) {
    googleInitError = error.toString();
  }
  await setupServiceLocator();
  // Restore the persisted app language (defaults to Arabic) before the
  // first frame so MaterialApp.router starts on the right locale.
  await LocaleService.instance.load();
  runApp(MyApp(googleInitError: googleInitError));
}

class MyApp extends StatefulWidget {
  const MyApp({super.key, this.googleInitError});
  final String? googleInitError;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final _router = createAppRouter(googleInitError: widget.googleInitError);
  late final LocaleService _localeService = LocaleService.instance;

  @override
  void initState() {
    super.initState();
    _localeService.addListener(_onLocaleChanged);
  }

  @override
  void dispose() {
    _localeService.removeListener(_onLocaleChanged);
    super.dispose();
  }

  void _onLocaleChanged() => setState(() {});

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: getIt<AuthCubit>(),
      child: MaterialApp.router(
        title: 'GEM Mobile Booking App',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        locale: Locale(_localeService.languageCode),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: _router,
      ),
    );
  }
}
