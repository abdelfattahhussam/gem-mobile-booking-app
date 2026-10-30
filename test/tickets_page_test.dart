import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gem_mobile_booking_app/features/home/data/user_ticket.dart';
import 'package:gem_mobile_booking_app/features/home/presentation/tickets_page.dart';
import 'package:gem_mobile_booking_app/l10n/app_localizations.dart';

Widget _localizedApp(Widget child, {Locale locale = const Locale('en')}) {
  return MaterialApp(
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: child,
  );
}

UserTicket _confirmedTicket() {
  return UserTicket.fromWorkerJson(const {
    'bookingId': 'booking-1',
    'status': 'confirmed',
    'totalPiasters': 35000,
    'currency': 'EGP',
    'visitDate': '2025-11-26',
    'startTime': '04:15',
    'ticketToken': 'tok-confirmed-0123456789abcdef0123456789abcdef',
    'items': [
      {'nameEn': 'Adult', 'nameAr': 'بالغ', 'quantity': 1},
    ],
  });
}

void main() {
  group('TicketsPage', () {
    testWidgets('renders the confirmed booking data without hardcoded values', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _localizedApp(
          TicketsPage(ticketsLoader: () async => [_confirmedTicket()]),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Tickets'), findsOneWidget);
      expect(find.text('Adult'), findsOneWidget);
      expect(find.text('2025-11-26'), findsOneWidget);
      expect(find.text('04:15'), findsOneWidget);
      expect(find.text('1'), findsOneWidget);
      expect(find.text('350EGP'), findsOneWidget);
      expect(find.text('View QR'), findsOneWidget);
      expect(find.text('View location'), findsOneWidget);
    });

    testWidgets('View QR shows the booking own token and no other', (
      WidgetTester tester,
    ) async {
      final second = UserTicket.fromWorkerJson(const {
        'bookingId': 'booking-2',
        'status': 'confirmed',
        'totalPiasters': 10000,
        'currency': 'EGP',
        'visitDate': '2025-12-01',
        'startTime': '10:00',
        'ticketToken': 'tok-second-0123456789abcdef0123456789abcdef',
        'items': [
          {'nameEn': 'Child', 'nameAr': 'طفل', 'quantity': 2},
        ],
      });

      await tester.pumpWidget(
        _localizedApp(
          TicketsPage(
            ticketsLoader: () async => [_confirmedTicket(), second],
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Each booking has its own View QR button.
      expect(find.text('View QR'), findsNWidgets(2));

      await tester.tap(find.text('View QR').first);
      await tester.pumpAndSettle();

      // The dialog QR encodes the tapped booking's own token.
      expect(
        find.byKey(const ValueKey<String>(
          'ticket-qr:booking-1:'
          'tok-confirmed-0123456789abcdef0123456789abcdef',
        )),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>(
          'ticket-qr:booking-2:'
          'tok-second-0123456789abcdef0123456789abcdef',
        )),
        findsNothing,
      );
    });

    testWidgets('never opens a QR dialog for a non-confirmed booking', (
      WidgetTester tester,
    ) async {
      final pending = UserTicket.fromWorkerJson(const {
        'bookingId': 'booking-3',
        'status': 'pending',
        'totalPiasters': 10000,
        'currency': 'EGP',
        'visitDate': '2025-12-01',
        'startTime': '10:00',
        'ticketToken': 'tok-pending-0123456789abcdef0123456789abcdef',
        'items': [
          {'nameEn': 'Adult', 'nameAr': 'بالغ', 'quantity': 1},
        ],
      });

      await tester.pumpWidget(
        _localizedApp(TicketsPage(ticketsLoader: () async => [pending])),
      );
      await tester.pumpAndSettle();

      // The button exists but is disabled, so no QR dialog can open.
      expect(find.text('View QR'), findsOneWidget);
      final button = tester.widget<ElevatedButton>(
        find.ancestor(
          of: find.text('View QR'),
          matching: find.byType(ElevatedButton),
        ),
      );
      expect(button.onPressed, isNull);
    });

    testWidgets('disables View QR with a used-note for checked-in tickets', (
      WidgetTester tester,
    ) async {
      final used = UserTicket.fromWorkerJson(const {
        'bookingId': 'booking-used',
        'status': 'confirmed',
        'used': true,
        'qrEligible': false,
        'qrReason': 'ticket_used',
        'totalPiasters': 20000,
        'currency': 'EGP',
        'visitDate': '2025-12-01',
        'startTime': '10:00',
        'ticketToken': 'tok-used-0123456789abcdef0123456789abcdef',
        'items': [
          {'nameEn': 'Adult', 'nameAr': 'بالغ', 'quantity': 1},
        ],
      });

      await tester.pumpWidget(
        _localizedApp(TicketsPage(ticketsLoader: () async => [used])),
      );
      await tester.pumpAndSettle();

      expect(find.text('Ticket used'), findsOneWidget);
      final button = tester.widget<ElevatedButton>(
        find.ancestor(
          of: find.text('View QR'),
          matching: find.byType(ElevatedButton),
        ),
      );
      expect(button.onPressed, isNull);
    });

    testWidgets('never lists a cancelled booking — its D1 record is kept', (
      WidgetTester tester,
    ) async {
      final cancelled = UserTicket.fromWorkerJson(const {
        'bookingId': 'booking-cancelled',
        'status': 'cancelled',
        'qrEligible': false,
        'qrReason': 'booking_cancelled',
        'totalPiasters': 20000,
        'currency': 'EGP',
        'visitDate': '2025-12-01',
        'startTime': '10:00',
        'ticketToken': 'tok-cancelled-0123456789abcdef0123456789abcdef',
        'items': [
          {'nameEn': 'Adult', 'nameAr': 'بالغ', 'quantity': 1},
        ],
      });

      await tester.pumpWidget(
        _localizedApp(TicketsPage(ticketsLoader: () async => [cancelled])),
      );
      await tester.pumpAndSettle();

      // The cancelled booking is not rendered at all (its record stays in
      // D1), so nothing can be opened or tapped.
      expect(find.text('Adult'), findsNothing);
      expect(find.text('View QR'), findsNothing);
      expect(find.text('Booking cancelled'), findsNothing);
    });

    testWidgets('disables View QR with a note once the visit ended', (
      WidgetTester tester,
    ) async {
      final ended = UserTicket.fromWorkerJson(const {
        'bookingId': 'booking-ended',
        'status': 'confirmed',
        'qrEligible': false,
        'qrReason': 'visit_ended',
        'totalPiasters': 20000,
        'currency': 'EGP',
        'visitDate': '2025-12-01',
        'startTime': '10:00',
        'ticketToken': 'tok-ended-0123456789abcdef0123456789abcdef',
        'items': [
          {'nameEn': 'Adult', 'nameAr': 'بالغ', 'quantity': 1},
        ],
      });

      await tester.pumpWidget(
        _localizedApp(TicketsPage(ticketsLoader: () async => [ended])),
      );
      await tester.pumpAndSettle();

      expect(find.text('Visit time ended'), findsOneWidget);
      final button = tester.widget<ElevatedButton>(
        find.ancestor(
          of: find.text('View QR'),
          matching: find.byType(ElevatedButton),
        ),
      );
      expect(button.onPressed, isNull);
    });

    testWidgets('shows the empty state with a Book a tour button', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _localizedApp(TicketsPage(ticketsLoader: () async => [])),
      );
      await tester.pumpAndSettle();

      expect(find.text('Tickets'), findsOneWidget);
      expect(
        find.textContaining("don't have any tickets"),
        findsOneWidget,
      );
      expect(find.text('Book a tour'), findsOneWidget);
    });
  });
}
