import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gem_mobile_booking_app/features/auth/presentation/cubit/sign_up_cubit.dart';
import 'package:gem_mobile_booking_app/features/auth/presentation/screens/sign_up_screen.dart';
import 'package:gem_mobile_booking_app/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fakes.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('SignUp screen renders all five fields', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: BlocProvider(
          create: (_) => SignUpCubit(repository: FakeAuthRepository()),
          child: const SignUpScreen(),
        ),
      ),
    );

    expect(find.text('Create your account'), findsOneWidget);
    expect(find.text('Name'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Phone number'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Confirm Password'), findsOneWidget);
    expect(find.text('Sign up'), findsOneWidget);
    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.text('Already have an account?'), findsOneWidget);
    expect(find.text('Continue as a guest'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
