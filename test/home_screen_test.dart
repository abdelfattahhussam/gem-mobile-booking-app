import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:gem_mobile_booking_app/app/router/app_router.dart';
import 'package:gem_mobile_booking_app/core/utils/visit_date_formatter.dart';
import 'package:gem_mobile_booking_app/features/booking/models/booking_models.dart';
import 'package:gem_mobile_booking_app/features/booking/presentation/widgets/admission_header.dart';
import 'package:gem_mobile_booking_app/features/booking/services/booking_api_service.dart';
import 'package:gem_mobile_booking_app/features/home/data/gem_content.dart';
import 'package:gem_mobile_booking_app/features/home/data/user_ticket.dart';
import 'package:gem_mobile_booking_app/features/home/data/user_tickets_repository.dart';
import 'package:gem_mobile_booking_app/features/home/presentation/article_details_page.dart';
import 'package:gem_mobile_booking_app/features/home/presentation/articles_page.dart';
import 'package:gem_mobile_booking_app/features/home/presentation/gallery_page.dart';
import 'package:gem_mobile_booking_app/features/home/presentation/gallery_viewer_page.dart';
import 'package:gem_mobile_booking_app/features/home/presentation/home_page.dart';
import 'package:gem_mobile_booking_app/features/home/presentation/ticket_details_page.dart';
import 'package:gem_mobile_booking_app/features/home/presentation/widgets/gem_bottom_nav_bar.dart';
import 'package:gem_mobile_booking_app/features/home/presentation/widgets/home_sections.dart';
import 'package:gem_mobile_booking_app/l10n/app_localizations.dart';
import 'package:get_it/get_it.dart';

/// Booking service stub so route tests never touch the network.
class _FakeBookingApiService extends BookingApiService {
  _FakeBookingApiService() : super(dio: Dio());

  @override
  Future<CatalogData> fetchCatalog() async {
    return const CatalogData(ticketTypes: <TicketType>[], slots: <VisitSlot>[]);
  }
}

/// Cancel-only stub recording cancellation attempts.
class _FakeCancelApiService extends BookingApiService {
  _FakeCancelApiService({this.fail = false}) : super(dio: Dio());

  final bool fail;
  int calls = 0;

  @override
  Future<void> cancelBooking({required String bookingId}) async {
    calls++;
    if (fail) throw Exception('visit_already_started');
  }
}

Widget _localizedApp(
  Widget home, {
  Locale locale = const Locale('en'),
}) {
  return MaterialApp(
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: home,
  );
}

Widget _localizedRouterApp(
  GoRouter router, {
  Locale locale = const Locale('en'),
}) {
  return MaterialApp.router(
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    routerConfig: router,
  );
}

Future<GoRouter> _pumpHomeRoute(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
}) async {
  final router = createAppRouter();
  addTearDown(router.dispose);
  await tester.pumpWidget(_localizedRouterApp(router, locale: locale));
  router.go(RoutePaths.home);
  await tester.pumpAndSettle();
  return router;
}

/// Scrolls the widget into view (when needed) and taps it.
Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
}

Future<List<UserTicket>> _emptyTickets() async => const <UserTicket>[];

void main() {
  final UserTicketsLoader noTickets = _emptyTickets;

  group('HomeHeader', () {
    testWidgets('renders the GEM wordmark image', (WidgetTester tester) async {
      await tester.pumpWidget(
        _localizedApp(const HomeHeader()),
      );

      expect(find.byType(Image), findsOneWidget);
    });
  });

  group('RecentTicketsSection', () {
    testWidgets('shows localized empty state with a Book a tour button', (
      WidgetTester tester,
    ) async {
      var booked = false;
      await tester.pumpWidget(
        _localizedApp(
          Scaffold(
            body: SingleChildScrollView(
              child: RecentTicketsSection(
                status: RecentTicketsStatus.empty,
                onBookTour: () => booked = true,
              ),
            ),
          ),
        ),
      );

      expect(find.text('Recent tickets'), findsOneWidget);
      expect(find.textContaining("don't have any tickets"), findsOneWidget);

      // No ticket cards are rendered for a user without tickets.
      expect(find.byType(Image), findsNothing);

      await tester.tap(find.text('Book a tour'));
      expect(booked, isTrue);
    });

    testWidgets('renders every real ticket in a carousel with its date', (
      WidgetTester tester,
    ) async {
      UserTicket? tapped;
      final visitDate = DateTime(2030, 12, 30);
      final expectedDate = formatVisitDateForLocale('en', visitDate);

      await tester.pumpWidget(
        _localizedApp(
          Scaffold(
            body: SingleChildScrollView(
              child: RecentTicketsSection(
                status: RecentTicketsStatus.ready,
                tickets: [
                  UserTicket(id: 'booking-1', visitDate: visitDate),
                  UserTicket(
                    id: 'booking-2',
                    visitDate: DateTime(2031, 1, 5),
                  ),
                ],
                onTicketTap: (ticket) => tapped = ticket,
              ),
            ),
          ),
        ),
      );

      expect(find.text('Recent tickets'), findsOneWidget);
      expect(find.text(expectedDate), findsOneWidget);
      expect(
        find.text(formatVisitDateForLocale('en', DateTime(2031, 1, 5))),
        findsOneWidget,
      );
      expect(find.byType(Image), findsNWidgets(2));

      await tester.tap(find.text(expectedDate));
      expect(tapped?.id, 'booking-1');
    });

    testWidgets('shows a progress indicator while loading', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _localizedApp(
          const Scaffold(
            body: SingleChildScrollView(
              child: RecentTicketsSection(status: RecentTicketsStatus.loading),
            ),
          ),
        ),
      );

      expect(find.text('Recent tickets'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });
  });

  group('BookATourSection', () {
    testWidgets('renders the real visit date and Book a tour button', (
      WidgetTester tester,
    ) async {
      var booked = false;
      final visitDate = DateTime(2030, 12, 30);

      await tester.pumpWidget(
        _localizedApp(
          Scaffold(
            body: BookATourSection(
              visitDate: visitDate,
              onBookTour: () => booked = true,
            ),
          ),
        ),
      );

      expect(
        find.text(formatVisitDateForLocale('en', visitDate)),
        findsOneWidget,
      );
      expect(find.text('Book a tour'), findsOneWidget);

      await tester.tap(find.text('Book a tour'));
      expect(booked, isTrue);
    });

    testWidgets('renders no date when no visit is scheduled', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _localizedApp(
          const Scaffold(body: BookATourSection()),
        ),
      );

      expect(find.text('Book a tour'), findsOneWidget);
      expect(find.textContaining('2025'), findsNothing);
      expect(find.textContaining('2030'), findsNothing);
    });
  });

  group('GallerySection', () {
    testWidgets('renders title, See all link, and image cards', (
      WidgetTester tester,
    ) async {
      var seeAllTapped = false;
      int? openedIndex;

      await tester.pumpWidget(
        _localizedApp(
          Scaffold(
            body: GallerySection(
              onSeeAll: () => seeAllTapped = true,
              onImageTap: (index) => openedIndex = index,
            ),
          ),
        ),
      );

      expect(find.text('Gallery'), findsOneWidget);
      expect(find.text('See all'), findsOneWidget);
      expect(find.byType(Image), findsNWidgets(GemGallery.images.length));

      await tester.tap(find.text('See all'));
      expect(seeAllTapped, isTrue);

      await tester.tap(find.byType(Image).at(1));
      expect(openedIndex, 1);
    });
  });

  group('AboutBookingSection', () {
    testWidgets('renders copy and both orange ticket buttons', (
      WidgetTester tester,
    ) async {
      var guidedTapped = false;
      var admissionTapped = false;

      await tester.pumpWidget(
        _localizedApp(
          Scaffold(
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
    testWidgets('renders title, See all, and cards with images', (
      WidgetTester tester,
    ) async {
      var seeAllTapped = false;
      GemArticle? openedArticle;

      await tester.pumpWidget(
        _localizedApp(
          Scaffold(
            body: SingleChildScrollView(
              child: ArticlesSection(
                onSeeAll: () => seeAllTapped = true,
                onArticleTap: (article) => openedArticle = article,
              ),
            ),
          ),
        ),
      );

      expect(find.text('Articles'), findsOneWidget);
      expect(find.text('See all'), findsOneWidget);
      expect(find.text('see more..'), findsNWidgets(2));

      expect(find.textContaining('Tutankhamun'), findsOneWidget);
      expect(find.textContaining('Ramses II'), findsOneWidget);
      expect(find.byType(Image), findsNWidgets(GemArticle.all.length));

      await tester.tap(find.text('See all'));
      expect(seeAllTapped, isTrue);

      await tester.tap(find.text('see more..').first);
      expect(openedArticle?.id, GemArticle.tutankhamunId);
    });
  });

  group('HomePage', () {
    testWidgets('renders all sections for a visitor without tickets', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _localizedApp(
          HomePage(
            ticketsLoader: noTickets,
            onBookTour: () {},
            onGuidedTourTicket: () {},
            onAdmissionTicket: () {},
            onSeeAllGallery: () {},
            onSeeAllArticles: () {},
            onOpenGalleryImage: (_) {},
            onOpenArticle: (_) {},
            onOpenTicket: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Recent tickets'), findsOneWidget);
      expect(find.textContaining("don't have any tickets"), findsOneWidget);
      expect(find.text('Gallery'), findsOneWidget);

      // The empty state carries the single Book a tour call to action.
      expect(find.text('Book a tour'), findsOneWidget);
      // No fabricated ticket or hardcoded date is shown.
      expect(find.textContaining('2025'), findsNothing);

      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -500),
      );
      await tester.pumpAndSettle();

      expect(find.text('About Booking'), findsOneWidget);
      expect(find.text('Articles'), findsOneWidget);
      expect(find.text('see more..'), findsNWidgets(2));
    });

    testWidgets('shows real tickets with dates and opens one on tap', (
      WidgetTester tester,
    ) async {
      UserTicket? opened;
      final firstDate = DateTime(2030, 12, 30);
      final formattedFirst = formatVisitDateForLocale('en', firstDate);

      await tester.pumpWidget(
        _localizedApp(
          HomePage(
            ticketsLoader: () async => [
              UserTicket(id: 'booking-1', visitDate: firstDate),
              UserTicket(id: 'booking-2', visitDate: DateTime(2031, 1, 5)),
            ],
            onBookTour: () {},
            onGuidedTourTicket: () {},
            onAdmissionTicket: () {},
            onSeeAllGallery: () {},
            onSeeAllArticles: () {},
            onOpenGalleryImage: (_) {},
            onOpenArticle: (_) {},
            onOpenTicket: (ticket) => opened = ticket,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Recent tickets'), findsOneWidget);
      expect(find.text(formattedFirst), findsWidgets);
      expect(
        find.text(formatVisitDateForLocale('en', DateTime(2031, 1, 5))),
        findsOneWidget,
      );

      // Empty state is hidden when tickets exist; the Figma Book a tour
      // section below still renders exactly one button.
      expect(find.text('Book a tour'), findsOneWidget);
      expect(
        find.textContaining("don't have any tickets"),
        findsNothing,
      );

      await tester.tap(find.text(formattedFirst).first);
      expect(opened?.id, 'booking-1');
    });

    testWidgets('keeps cancelled, visit-ended and used bookings off Home', (
      WidgetTester tester,
    ) async {
      final activeDate = DateTime(2031, 5, 1);
      final cancelledDate = DateTime(2031, 6, 1);
      final endedDate = DateTime(2031, 4, 1);
      final usedDate = DateTime(2031, 3, 1);

      await tester.pumpWidget(
        _localizedApp(
          HomePage(
            ticketsLoader: () async => [
              UserTicket.fromWorkerJson(const {
                'bookingId': 'booking-active',
                'status': 'confirmed',
                'used': false,
                'qrEligible': true,
                'qrReason': null,
                'visitDate': '2031-05-01',
                'startTime': '10:00',
                'items': [],
              }),
              // Confirmed but already checked in — must not appear on
              // Home (it stays listed on the Tickets tab, QR disabled).
              UserTicket.fromWorkerJson(const {
                'bookingId': 'booking-used',
                'status': 'confirmed',
                'used': true,
                'qrEligible': false,
                'qrReason': 'ticket_used',
                'visitDate': '2031-03-01',
                'startTime': '10:00',
                'items': [],
              }),
              UserTicket.fromWorkerJson(const {
                'bookingId': 'booking-cancelled',
                'status': 'cancelled',
                'used': false,
                'qrEligible': false,
                'qrReason': 'booking_cancelled',
                'visitDate': '2031-06-01',
                'startTime': '10:00',
                'items': [],
              }),
              // Still 'confirmed', but the Worker marks the visit ended
              // (past day) — it must not appear in Recent tickets.
              UserTicket.fromWorkerJson(const {
                'bookingId': 'booking-ended',
                'status': 'confirmed',
                'used': false,
                'qrEligible': false,
                'qrReason': 'visit_ended',
                'visitDate': '2031-04-01',
                'startTime': '10:00',
                'items': [],
              }),
            ],
            onBookTour: () {},
            onGuidedTourTicket: () {},
            onAdmissionTicket: () {},
            onSeeAllGallery: () {},
            onSeeAllArticles: () {},
            onOpenGalleryImage: (_) {},
            onOpenArticle: (_) {},
            onOpenTicket: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      // The active ticket is shown (in the recent list and the visit-date
      // section); cancelled and visit-ended ones never are.
      expect(
        find.text(formatVisitDateForLocale('en', activeDate)),
        findsWidgets,
      );
      expect(
        find.text(formatVisitDateForLocale('en', cancelledDate)),
        findsNothing,
      );
      expect(
        find.text(formatVisitDateForLocale('en', endedDate)),
        findsNothing,
      );
      expect(
        find.text(formatVisitDateForLocale('en', usedDate)),
        findsNothing,
      );
    });

    testWidgets('Guided tour ticket shows a localized Coming soon message', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _localizedApp(
          HomePage(
            ticketsLoader: noTickets,
            onBookTour: () {},
            onAdmissionTicket: () {},
            onSeeAllGallery: () {},
            onSeeAllArticles: () {},
            onOpenGalleryImage: (_) {},
            onOpenArticle: (_) {},
            onOpenTicket: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      await _tapVisible(tester, find.text('Guided tour ticket'));
      await tester.pump();

      expect(find.text('Coming soon'), findsOneWidget);
    });

    testWidgets('renders Arabic layout for the Arabic locale', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _localizedApp(
          HomePage(
            ticketsLoader: noTickets,
            onBookTour: () {},
            onGuidedTourTicket: () {},
            onAdmissionTicket: () {},
            onSeeAllGallery: () {},
            onSeeAllArticles: () {},
            onOpenGalleryImage: (_) {},
            onOpenArticle: (_) {},
            onOpenTicket: (_) {},
          ),
          locale: const Locale('ar'),
        ),
      );
      await tester.pumpAndSettle();

      final direction = tester.widget<Directionality>(
        find.byType(Directionality).first,
      );
      expect(direction.textDirection, TextDirection.rtl);

      expect(find.text('التذاكر الأخيرة'), findsOneWidget);
      expect(find.text('المعرض'), findsOneWidget);
      expect(find.text('احجز جولة'), findsOneWidget);
      expect(find.text('عرض الكل'), findsNWidgets(2));
      expect(find.text('عن الحجز'), findsOneWidget);
      expect(find.text('المقالات'), findsOneWidget);
    });
  });

  group('GemBottomNavBar', () {
    testWidgets('renders 5 destinations and notifies on tap', (
      WidgetTester tester,
    ) async {
      var selectedIndex = -1;

      await tester.pumpWidget(
        _localizedApp(
          Scaffold(
            bottomNavigationBar: GemBottomNavBar(
              currentIndex: 0,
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
      expect(selectedIndex, 3);
    });

    testWidgets('follows the Arabic layout direction', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _localizedApp(
          Scaffold(
            bottomNavigationBar: GemBottomNavBar(
              currentIndex: 4,
              onTap: (_) {},
            ),
          ),
          locale: const Locale('ar'),
        ),
      );

      expect(find.text('الرئيسية'), findsOneWidget);
      expect(find.text('استكشف'), findsOneWidget);
      expect(find.text('مسح QR'), findsOneWidget);
      expect(find.text('الحجوزات'), findsOneWidget);

      // RTL: destinations run right to left, so Explore sits to the right of
      // Scan QR, which sits to the right of Booking.
      final explore = tester.getCenter(find.text('استكشف'));
      final scan = tester.getCenter(find.text('مسح QR'));
      final booking = tester.getCenter(find.text('الحجوزات'));
      expect(explore.dx, greaterThan(scan.dx));
      expect(scan.dx, greaterThan(booking.dx));
    });
  });

  group('TicketDetailsPage', () {
    testWidgets('renders the real ticket data and the supplied artwork', (
      WidgetTester tester,
    ) async {
      final visitDate = DateTime(2030, 12, 30);
      final ticket = UserTicket(
        id: 'booking-1',
        visitDate: visitDate,
        ticketTypeEn: 'Egyptian - Adult',
        ticketTypeAr: 'مصري - بالغ',
        status: 'confirmed',
        totalPiasters: 20000,
        currency: 'EGP',
      );

      await tester.pumpWidget(
        _localizedApp(TicketDetailsPage(ticket: ticket)),
      );

      expect(find.text('Ticket details'), findsOneWidget);
      expect(
        find.text(formatVisitDateForLocale('en', visitDate)),
        findsOneWidget,
      );
      expect(find.text('Ticket type'), findsOneWidget);
      expect(find.text('Egyptian - Adult'), findsOneWidget);
      expect(find.text('Confirmed'), findsOneWidget);
      // The booking reference (UUID) is internal-only and never rendered.
      expect(find.text('Booking reference'), findsNothing);
      expect(find.text('booking-1'), findsNothing);
      expect(find.text('200.00 EGP'), findsOneWidget);
      expect(find.byType(Image), findsOneWidget);
      // Confirmed tickets offer a cancellation flow.
      expect(find.text('Cancel Booking'), findsOneWidget);
    });

    testWidgets('hides the cancel action for non-confirmed tickets', (
      WidgetTester tester,
    ) async {
      final ticket = UserTicket(
        id: 'booking-pending',
        status: 'pending',
        totalPiasters: 20000,
        currency: 'EGP',
      );

      await tester.pumpWidget(
        _localizedApp(TicketDetailsPage(ticket: ticket)),
      );

      expect(find.text('Cancel Booking'), findsNothing);
    });

    testWidgets('cancels a confirmed booking after explicit confirmation', (
      WidgetTester tester,
    ) async {
      final service = _FakeCancelApiService();
      final ticket = UserTicket(
        id: 'booking-9',
        status: 'confirmed',
        totalPiasters: 20000,
        currency: 'EGP',
      );

      await tester.pumpWidget(
        _localizedApp(
          TicketDetailsPage(ticket: ticket, bookingApiService: service),
        ),
      );

      await _tapVisible(tester, find.text('Cancel Booking'));
      await tester.pumpAndSettle();

      // Confirmation dialog is shown before any API call happens.
      expect(service.calls, 0);
      expect(find.text('Cancel this booking?'), findsOneWidget);

      await tester.tap(find.text('Yes, cancel booking'));
      await tester.pumpAndSettle();

      // The service was called exactly once with the flow completed and
      // the page popped back to the caller.
      expect(service.calls, 1);
      expect(find.text('Cancel this booking?'), findsNothing);
    });

    testWidgets('surfaces the backend reason when cancel is rejected', (
      WidgetTester tester,
    ) async {
      final service = _FakeCancelApiService(fail: true);
      final ticket = UserTicket(
        id: 'booking-9',
        status: 'confirmed',
        totalPiasters: 20000,
        currency: 'EGP',
      );

      await tester.pumpWidget(
        _localizedApp(
          TicketDetailsPage(ticket: ticket, bookingApiService: service),
        ),
      );

      await _tapVisible(tester, find.text('Cancel Booking'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Yes, cancel booking'));
      await tester.pumpAndSettle();

      expect(service.calls, 1);
      expect(find.textContaining('Could not cancel the booking'),
          findsOneWidget);
      // The backend rejection reason is surfaced to the user.
      expect(find.textContaining('visit_already_started'), findsOneWidget);
    });

    testWidgets('shows the localized not-found message without a ticket', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _localizedApp(const TicketDetailsPage(ticketId: 'unknown')),
      );
      await tester.pumpAndSettle();

      expect(find.text('Ticket details'), findsOneWidget);
      expect(find.text('We could not find this ticket.'), findsOneWidget);
    });
  });

  group('Router navigation', () {
    setUp(() async {
      await GetIt.instance.reset();
      GetIt.instance.registerLazySingleton<BookingApiService>(
        _FakeBookingApiService.new,
      );
    });

    tearDown(() async {
      await GetIt.instance.reset();
    });

    testWidgets('each bottom navigation item opens its own route', (
      WidgetTester tester,
    ) async {
      final router = await _pumpHomeRoute(tester);
      expect(router.state.uri.path, '/home');
      expect(find.text('Recent tickets'), findsOneWidget);

      await tester.tap(find.text('Explore'));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/explore');
      expect(find.text('Explore the Museum'), findsOneWidget);

      await tester.tap(find.text('Scan QR'));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/scan');
      expect(find.text('Artifact & Entry Scanner'), findsOneWidget);

      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/profile');
      expect(find.text('Guest Visitor'), findsOneWidget);

      await tester.tap(find.text('Booking'));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/booking');
      // The Bookings tab opens the Tickets screen, not the checkout flow.
      expect(find.text('Tickets'), findsOneWidget);

      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/home');
      expect(find.text('Recent tickets'), findsOneWidget);

      // The bottom navigation stays fixed while home content scrolls.
      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -600),
      );
      await tester.pumpAndSettle();
      expect(find.text('Explore'), findsOneWidget);
      expect(find.text('Profile'), findsOneWidget);
      expect(find.text('Articles'), findsOneWidget);
    });

    testWidgets('Book a tour opens the existing booking flow with back', (
      WidgetTester tester,
    ) async {
      final router = await _pumpHomeRoute(tester);

      await _tapVisible(tester, find.text('Book a tour'));
      await tester.pumpAndSettle();

      expect(find.text('Admission ticket'), findsWidgets);
      expect(find.text('Recent tickets'), findsNothing);
      expect(router.state.uri.path, '/booking/checkout');

      await tester.tap(find.descendant(of: find.byType(AdmissionHeader), matching: find.byIcon(Icons.arrow_back)));
      await tester.pumpAndSettle();

      expect(find.text('Recent tickets'), findsOneWidget);
      expect(router.state.uri.path, '/home');
    });

    testWidgets('Admission ticket opens the existing booking flow', (
      WidgetTester tester,
    ) async {
      final router = await _pumpHomeRoute(tester);

      await _tapVisible(tester, find.text('Admission ticket'));
      await tester.pumpAndSettle();

      expect(find.text('Admission ticket'), findsWidgets);
      expect(router.state.uri.path, '/booking/checkout');
    });

    testWidgets('Gallery See all opens the listing and the image viewer', (
      WidgetTester tester,
    ) async {
      final router = await _pumpHomeRoute(tester);

      await _tapVisible(tester, find.text('See all').first);
      await tester.pumpAndSettle();
      expect(find.byType(GalleryPage), findsOneWidget);
      expect(router.state.uri.path, '/gallery');
      expect(find.byType(Image), findsNWidgets(GemGallery.images.length));

      await _tapVisible(tester, find.byType(Image).first);
      await tester.pumpAndSettle();

      expect(find.byType(GalleryViewerPage), findsOneWidget);
      expect(find.text('1 of 4'), findsOneWidget);
      expect(router.state.uri.path, '/gallery/viewer');

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.byType(GalleryPage), findsOneWidget);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('Recent tickets'), findsOneWidget);
      expect(router.state.uri.path, '/home');
    });

    testWidgets('Articles See all opens the listing and the details page', (
      WidgetTester tester,
    ) async {
      final router = await _pumpHomeRoute(tester);

      await _tapVisible(tester, find.text('See all').last);
      await tester.pumpAndSettle();
      expect(find.byType(ArticlesPage), findsOneWidget);
      expect(router.state.uri.path, '/articles');

      await tester.tap(find.byType(ArticleCard).first);
      await tester.pumpAndSettle();

      expect(find.byType(ArticleDetailsPage), findsOneWidget);
      expect(find.text('Tutankhamun, the Boy King'), findsOneWidget);
      expect(find.textContaining('Howard Carter'), findsOneWidget);
      expect(router.state.uri.path, '/articles/tutankhamun');

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.byType(ArticlesPage), findsOneWidget);
    });

    testWidgets('English locale keeps an LTR bottom navigation order', (
      WidgetTester tester,
    ) async {
      await _pumpHomeRoute(tester);

      final explore = tester.getCenter(find.text('Explore'));
      final scan = tester.getCenter(find.text('Scan QR'));
      final profile = tester.getCenter(find.text('Profile'));

      expect(explore.dx, lessThan(scan.dx));
      expect(scan.dx, lessThan(profile.dx));

      final direction = tester.widget<Directionality>(
        find.byType(Directionality).first,
      );
      expect(direction.textDirection, TextDirection.ltr);
    });

    testWidgets('Arabic locale renders the Home route in RTL', (
      WidgetTester tester,
    ) async {
      final router = await _pumpHomeRoute(
        tester,
        locale: const Locale('ar'),
      );
      expect(router.state.uri.path, '/home');

      final direction = tester.widget<Directionality>(
        find.byType(Directionality).first,
      );
      expect(direction.textDirection, TextDirection.rtl);

      expect(find.text('التذاكر الأخيرة'), findsOneWidget);
      expect(find.text('احجز جولة'), findsOneWidget);
      expect(find.text('استكشف'), findsOneWidget);
    });
  });
}
