import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gem_mobile_booking_app/features/auth/presentation/cubit/sign_in_cubit.dart';
import 'package:gem_mobile_booking_app/features/auth/presentation/screens/sign_in_screen.dart';
import 'package:gem_mobile_booking_app/l10n/app_localizations.dart';

import 'fakes.dart';

Widget _buildScreen(FakeAuthRepository repository) {
  return MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('en'),
    home: BlocProvider(
      create: (_) => SignInCubit(repository: repository),
      child: const SignInScreen(),
    ),
  );
}

void main() {
  testWidgets('renders title, phone field and password field', (tester) async {
    await tester.pumpWidget(_buildScreen(FakeAuthRepository()));

    expect(find.text('Sign in\nto your account'), findsOneWidget);
    expect(find.text('Phone number'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Sign in'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('toggles between phone and email identifier modes',
      (tester) async {
    await tester.pumpWidget(_buildScreen(FakeAuthRepository()));

    expect(find.text('Phone number'), findsOneWidget);

    await tester.tap(find.text('Use email instead'));
    await tester.pump();

    expect(find.text('Phone number'), findsNothing);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Use phone number instead'), findsOneWidget);

    await tester.tap(find.text('Use phone number instead'));
    await tester.pump();

    expect(find.text('Phone number'), findsOneWidget);
    expect(find.text('Email'), findsNothing);
  });

  testWidgets('shows field errors after submitting invalid input',
      (tester) async {
    await tester.pumpWidget(_buildScreen(FakeAuthRepository()));

    await tester.tap(find.text('Sign in'));
    await tester.pump();

    expect(find.text('Phone number is required'), findsOneWidget);
    expect(find.text('Password is required'), findsOneWidget);
  });
}
