import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:gem_mobile_booking_app/features/home/presentation/home_page.dart';
import 'package:gem_mobile_booking_app/features/home/presentation/home_shell_page.dart';
import 'package:gem_mobile_booking_app/features/home/presentation/widgets/gem_bottom_nav_bar.dart';
import 'package:gem_mobile_booking_app/features/home/presentation/widgets/home_sections.dart';

void main() {
  group('HomeHeader', () {
    testWidgets('renders GEM wordmark image', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: HomeHeader())),
      );

      final imageFinder = find.byType(Image);
      expect(imageFinder, findsOneWidget);
      expect(find.bySemanticsLabel('GEM logo'), findsOneWidget);
    });
  });

  group('RecentTicketsSection', () {
    testWidgets('renders section title and static admission ticket image', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(child: RecentTicketsSection()),
          ),
        ),
      );

      expect(find.text('Recent tickets'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Admission ticket - GEM Discovery Challenge'),
        findsOneWidget,
      );
    });
  });

  group('BookATourSection', () {
    testWidgets('renders date and Book a tour button with callback', (
      WidgetTester tester,
    ) async {
      bool tapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BookATourSection(
              onBookTour: () => tapped = true,
            ),
          ),
        ),
      );

      expect(find.text('Tue, 30 Dec 2025'), findsOneWidget);
      expect(find.text('Book a tour'), findsOneWidget);

      await tester.tap(find.text('Book a tour'));
      expect(tapped, isTrue);
    });
  });

  group('GallerySection', () {
    testWidgets('renders Gallery title, see all link, and image cards', (
      WidgetTester tester,
    ) async {
      bool seeAllTapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: GallerySection(
              onSeeAll: () => seeAllTapped = true,
            ),
          ),
        ),
      );

      expect(find.text('Gallery'), findsOneWidget);
      expect(find.text('see all'), findsOneWidget);

      await tester.tap(find.text('see all'));
      expect(seeAllTapped, isTrue);

      expect(find.byType(ListView), findsOneWidget);
      expect(find.bySemanticsLabel('Gallery image 1'), findsOneWidget);
    });
  });

  group('AboutBookingSection', () {
    testWidgets('renders copy and two orange ticket buttons', (
      WidgetTester tester,
    ) async {
      bool guidedTapped = false;
      bool admissionTapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: AboutBookingSection(
                onGuidedTourTicket: () => guidedTapped = true,
                onAdmissionTicket: () => admissionTapped = true,
              ),
            ),
          ),
        ),
      );

      expect(find.text('About Booking'), findsOneWidget);
      expect(find.text('Guided tour ticket'), findsOneWidget);
      expect(find.text('Admission ticket'), findsOneWidget);

      expect(
        find.textContaining('integrated booking service'),
        findsOneWidget,
      );

      await tester.tap(find.text('Guided tour ticket'));
      expect(guidedTapped, isTrue);

      await tester.tap(find.text('Admission ticket'));
      expect(admissionTapped, isTrue);
    });
  });

  group('ArticlesSection', () {
    testWidgets('renders Articles title, see all, and cards with images', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(child: ArticlesSection()),
          ),
        ),
      );

      expect(find.text('Articles'), findsOneWidget);
      expect(find.text('see all'), findsOneWidget);
      expect(find.text('see more..'), findsNWidgets(2));

      expect(find.textContaining('Tutankhamun'), findsOneWidget);
      expect(find.bySemanticsLabel('Tutankhamun golden mask'), findsOneWidget);

      expect(find.textContaining('Ramses II'), findsOneWidget);
      expect(find.bySemanticsLabel('Ramses II statue at GEM'), findsOneWidget);
    });
  });

  group('HomePage', () {
    testWidgets('renders scrollable layout with all sections', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(home: HomePage()),
      );

      expect(find.text('Recent tickets'), findsOneWidget);
      expect(find.text('Book a tour'), findsOneWidget);
      expect(find.text('Gallery'), findsOneWidget);

      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -500),
      );
      await tester.pumpAndSettle();

      expect(find.text('About Booking'), findsOneWidget);
      expect(find.text('Articles'), findsOneWidget);
    });
  });

  group('GemBottomNavBar', () {
    testWidgets('renders 5 destinations and notifies on tap', (
      WidgetTester tester,
    ) async {
      int selectedIndex = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            bottomNavigationBar: GemBottomNavBar(
              currentIndex: selectedIndex,
              onTap: (index) => selectedIndex = index,
            ),
          ),
        ),
      );

      expect(find.text('Explore'), findsOneWidget);
      expect(find.text('Scan QR'), findsOneWidget);
      expect(find.text('Booking'), findsOneWidget);
      expect(find.text('Profile'), findsOneWidget);

      await tester.tap(find.text('Booking'));
      expect(selectedIndex, equals(3));
    });
  });

  group('HomeShellPage', () {
    testWidgets('renders Home tab content by default', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(home: HomeShellPage()),
      );

      expect(find.text('Recent tickets'), findsOneWidget);
      expect(find.text('Book a tour'), findsOneWidget);
    });

    testWidgets('switches to Booking tab when Book a tour is tapped', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(home: HomeShellPage()),
      );

      await tester.tap(find.text('Book a tour'));
      await tester.pumpAndSettle();

      expect(find.text('Museum Tickets & Tours'), findsOneWidget);
      expect(find.text('Book Tickets & Checkout'), findsOneWidget);
    });

    testWidgets('switches tabs on bottom navigation interaction', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(home: HomeShellPage()),
      );

      // Explore tab
      await tester.tap(find.text('Explore'));
      await tester.pumpAndSettle();
      expect(find.text('Explore the Museum'), findsOneWidget);

      // Scan QR tab
      await tester.tap(find.text('Scan QR'));
      await tester.pumpAndSettle();
      expect(find.text('Artifact & Entry Scanner'), findsOneWidget);

      // Profile tab
      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      expect(find.text('Guest Visitor'), findsOneWidget);
    });
  });
}
