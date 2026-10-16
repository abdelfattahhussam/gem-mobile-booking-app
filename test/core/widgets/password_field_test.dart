import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gem_mobile_booking_app/core/widgets/password_field.dart';
import 'package:gem_mobile_booking_app/l10n/app_localizations.dart';

Widget _wrap(Widget child) {
  return MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('en'),
    home: Scaffold(body: Center(child: SizedBox(width: 343, child: child))),
  );
}

void main() {
  testWidgets('PasswordField obscures text by default', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      _wrap(
        PasswordField(
          label: 'Password',
          controller: controller,
          helperText: 'Use at least 8 characters',
        ),
      ),
    );

    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.obscureText, isTrue);

    await tester.enterText(find.byType(TextField), 'secret123');
    expect(controller.text, 'secret123');
  });

  testWidgets('PasswordField toggles visibility', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      _wrap(PasswordField(label: 'Password', controller: controller)),
    );

    expect(tester.widget<TextField>(find.byType(TextField)).obscureText, isTrue);

    await tester.tap(find.byKey(const Key('password_visibility_toggle')));
    await tester.pump();

    expect(tester.widget<TextField>(find.byType(TextField)).obscureText,
        isFalse);

    await tester.tap(find.byKey(const Key('password_visibility_toggle')));
    await tester.pump();

    expect(tester.widget<TextField>(find.byType(TextField)).obscureText,
        isTrue);
  });

  testWidgets('PasswordField displays error text', (tester) async {
    await tester.pumpWidget(
      _wrap(
        const PasswordField(
          label: 'Password',
          errorText: 'Use at least 8 characters',
        ),
      ),
    );

    expect(find.text('Use at least 8 characters'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
