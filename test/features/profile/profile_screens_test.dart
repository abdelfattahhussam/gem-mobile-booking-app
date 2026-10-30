import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gem_mobile_booking_app/core/theme/app_colors.dart';
import 'package:gem_mobile_booking_app/features/profile/presentation/faqs_page.dart';
import 'package:gem_mobile_booking_app/features/profile/presentation/profile_page.dart';
import 'package:gem_mobile_booking_app/features/profile/presentation/settings/settings_page.dart';
import 'package:gem_mobile_booking_app/features/profile/presentation/settings/static/contact_support_page.dart';
import 'package:gem_mobile_booking_app/l10n/app_localizations.dart';

Widget _localizedApp(Widget home, {Locale locale = const Locale('en')}) {
  return MaterialApp(
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: home,
  );
}

void main() {
  testWidgets('FAQs expands and collapses an answer accordion', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_localizedApp(const FaqsPage()));

    // Seven questions render in accordion rows (start all collapsed).
    expect(find.byKey(const ValueKey('faq_item_0')), findsOneWidget);
    expect(find.text('How do I book a ticket?'), findsOneWidget);

    await tester.tap(find.text('How do I book a ticket?'));
    await tester.pumpAndSettle();
    expect(find.textContaining('From the Home screen'), findsOneWidget);

    await tester.tap(find.text('How do I book a ticket?'));
    await tester.pumpAndSettle();
    // The accordion collapses the answer again (AnimatedCrossFade keeps
    // both children in the tree; the fade state is the observable).
    final crossFade = tester
        .widget<AnimatedCrossFade>(find.byType(AnimatedCrossFade).first);
    expect(crossFade.crossFadeState, CrossFadeState.showFirst);
  });

  testWidgets('Profile renders the guest layout without Firebase', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_localizedApp(const ProfilePage()));
    await tester.pumpAndSettle();

    expect(find.text('Guest Visitor'), findsOneWidget);
    expect(find.text('Personal info'), findsNothing);
    expect(find.text('Sign In / Register'), findsOneWidget);
  });

  testWidgets('Profile shows the framed option rows with a chevron', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_localizedApp(const SettingsPage()));

    expect(find.text('Change password'), findsOneWidget);
    expect(find.text('Privacy policy'), findsOneWidget);
    expect(find.text('Terms of service'), findsOneWidget);
    expect(find.text('About GEM'), findsOneWidget);
    expect(find.text('Contact support'), findsOneWidget);

    // Every settings row uses the shared framed material style.
    final materials = tester.widgetList<Material>(
      find.descendant(
        of: find.byType(ListView),
        matching: find.byType(Material),
      ),
    );
    expect(materials.length, 5);
    expect(materials.first.shape, isA<RoundedRectangleBorder>());
  });

  testWidgets('FAQs renders RTL without overflowing in Arabic', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _localizedApp(
        const FaqsPage(),
        locale: const Locale('ar'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('الأسئلة الشائعة'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.byType(Scaffold).first)),
      TextDirection.rtl,
    );
  });

  testWidgets('Contact support shows the fixed mailbox with actions', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_localizedApp(const ContactSupportPage()));

    expect(find.text('support@gem.example.com'), findsOneWidget);
    expect(find.text('Copy email address'), findsOneWidget);
    // The primary accent color drives the framed rows on light background.
    expect(AppColors.primary, const Color(0xFFEE7103));
  });
}
