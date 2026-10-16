import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gem_mobile_booking_app/core/utils/country_data.dart';
import 'package:gem_mobile_booking_app/core/widgets/phone_field.dart';
import 'package:gem_mobile_booking_app/l10n/app_localizations.dart';

Widget _wrap(Widget child) {
  return MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('en'),
    home: Scaffold(
      body: SingleChildScrollView(child: SizedBox(width: 375, child: child)),
    ),
  );
}

void main() {
  testWidgets('PhoneField defaults to Egypt with the expected hint',
      (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      _wrap(
        PhoneField(
          label: 'Phone number',
          nationalController: controller,
        ),
      ),
    );

    expect(find.text('Phone number'), findsOneWidget);
    expect(find.text('EG'), findsOneWidget);
    expect(find.text('+20 000 000 0000'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('PhoneField converts Arabic-Indic digits to ASCII',
      (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      _wrap(
        PhoneField(
          label: 'Phone number',
          nationalController: controller,
        ),
      ),
    );

    await tester.enterText(find.byType(TextField), '٠١٠٠١٢٣٤٥٦٧');
    expect(controller.text, '01001234567');
  });

  testWidgets('PhoneField strips pasted non-digit characters', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      _wrap(
        PhoneField(
          label: 'Phone number',
          nationalController: controller,
        ),
      ),
    );

    await tester.enterText(find.byType(TextField), '0100 123-4567');
    expect(controller.text, '01001234567');
  });

  testWidgets('PhoneField opens the country sheet and updates the dial code',
      (tester) async {
    final controller = TextEditingController();
    CountryEntry? selected;
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      _wrap(
        PhoneField(
          label: 'Phone number',
          nationalController: controller,
          onCountryChanged: (country) => selected = country,
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('phone_country_selector')));
    await tester.pumpAndSettle();

    expect(find.text('Saudi Arabia'), findsOneWidget);

    await tester.tap(find.text('Saudi Arabia'));
    await tester.pumpAndSettle();

    expect(find.text('SA'), findsOneWidget);
    expect(find.text('+966 000 000 0000'), findsOneWidget);
    expect(selected?.isoCode, 'SA');
    expect(selected?.dialCode, '966');
  });

  testWidgets('PhoneField displays error text', (tester) async {
    await tester.pumpWidget(
      _wrap(
        const PhoneField(
          label: 'Phone number',
          errorText: 'Enter a valid phone number',
        ),
      ),
    );

    expect(find.text('Enter a valid phone number'), findsOneWidget);
  });
}
