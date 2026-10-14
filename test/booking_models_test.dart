import 'package:flutter_test/flutter_test.dart';
import 'package:gem_mobile_booking_app/features/booking/models/booking_models.dart';

void main() {
  group('BookingModels', () {
    test('TicketType deserializes properly and calculates EGP correctly', () {
      final json = {
        'id': 'eg_adult',
        'nationalityCategory': 'egyptian',
        'visitorType': 'adult',
        'nameAr': 'مصر - بالغ',
        'nameEn': 'Egyptian - Adult',
        'descriptionAr': 'تذكرة دخول عامة',
        'descriptionEn': 'General admission ticket',
        'pricePiasters': 20000,
        'currency': 'EGP',
        'requiresEligibilityProof': false,
        'eligibilityNotesAr': '',
        'eligibilityNotesEn': '',
      };

      final ticket = TicketType.fromJson(json);
      expect(ticket.id, 'eg_adult');
      expect(ticket.pricePiasters, 20000);
      expect(ticket.priceEgp, 200.0);
      expect(ticket.currency, 'EGP');
      expect(ticket.nameEn, 'Egyptian - Adult');
    });

    test('VisitSlot deserializes and computes time label', () {
      final json = {
        'id': 'slot_123',
        'date': '2026-10-15',
        'startTime': '09:00',
        'endTime': '11:00',
        'capacity': 50,
        'remaining': 35,
      };

      final slot = VisitSlot.fromJson(json);
      expect(slot.id, 'slot_123');
      expect(slot.timeLabel, '09:00 - 11:00');
      expect(slot.remaining, 35);
    });

    test('CustomerBilling serializes properly to JSON', () {
      const billing = CustomerBilling(
        firstName: 'Farida',
        lastName: 'Mansour',
        email: 'farida@example.com',
        phoneNumber: '+201012345678',
        city: 'Giza',
      );

      final map = billing.toJson();
      expect(map['firstName'], 'Farida');
      expect(map['lastName'], 'Mansour');
      expect(map['email'], 'farida@example.com');
      expect(map['phoneNumber'], '+201012345678');
      expect(map['city'], 'Giza');
      expect(map['country'], 'EGY');
    });

    test('PaymentStatusResult evaluates status flags accurately', () {
      final confirmed = PaymentStatusResult.fromJson({
        'paymentAttemptId': 'att_123',
        'bookingId': 'book_456',
        'paymentStatus': 'succeeded',
        'bookingStatus': 'confirmed',
        'amountPiasters': 45000,
        'currency': 'EGP',
        'holdExpiresAt': 1728950000,
        'ticketToken': 'a'*64,
      });

      expect(confirmed.isConfirmed, isTrue);
      expect(confirmed.isFailed, isFalse);
      expect(confirmed.isExpired, isFalse);
      expect(confirmed.amountEgp, 450.0);

      final failed = PaymentStatusResult.fromJson({
        'paymentAttemptId': 'att_123',
        'bookingId': 'book_456',
        'paymentStatus': 'failed',
        'bookingStatus': 'pending',
        'amountPiasters': 45000,
        'currency': 'EGP',
        'holdExpiresAt': 1728950000,
        'error': 'insufficient_funds',
      });

      expect(failed.isConfirmed, isFalse);
      expect(failed.isFailed, isTrue);
      expect(failed.isExpired, isFalse);

      final expired = PaymentStatusResult.fromJson({
        'paymentAttemptId': 'att_123',
        'bookingId': 'book_456',
        'paymentStatus': 'succeeded',
        'bookingStatus': 'expired',
        'amountPiasters': 45000,
        'currency': 'EGP',
        'holdExpiresAt': 1728950000,
      });

      // Crucial: payment might be succeeded, but if booking is expired, isConfirmed MUST be false!
      expect(expired.isConfirmed, isFalse);
      expect(expired.isExpired, isTrue);
      expect(expired.ticketToken, isNull);
    });

    test('QuoteResult deserializes actual Worker quote response (nested slot, no slotId at root)', () {
      // Reproduces the exact Worker /api/bookings/quote response structure that previously caused
      // "Failed to hold booking: type 'Null' is not a subtype of type 'String' in type cast"
      final workerQuoteResponse = {
        'slot': {
          'id': '2026-10-15_1100',
          'date': '2026-10-15',
          'startTime': '11:00',
        },
        'items': [
          {
            'ticketTypeId': 'egyptian_adult',
            'nameAr': 'مصري - بالغ',
            'nameEn': 'Egyptian - Adult',
            'nationalityCategory': 'egyptian',
            'visitorType': 'adult',
            'quantity': 2,
            'unitPricePiasters': 10000,
            'lineTotalPiasters': 20000,
            'requiresEligibilityProof': false,
          }
        ],
        'visitorCount': 2,
        'totalPiasters': 20000,
        'currency': 'EGP',
        'remainingCapacity': 98,
        'reservesSeats': false,
      };

      final quote = QuoteResult.fromJson(workerQuoteResponse);
      expect(quote.slotId, '2026-10-15_1100');
      expect(quote.visitorCount, 2);
      expect(quote.totalPiasters, 20000);
      expect(quote.subtotalPiasters, 20000);
      expect(quote.discountPiasters, 0);
      expect(quote.currency, 'EGP');
      expect(quote.totalEgp, 200.0);
      expect(quote.items.length, 1);
      expect(quote.items.first.ticketTypeId, 'egyptian_adult');
      expect(quote.items.first.unitPricePiasters, 10000);
      expect(quote.items.first.lineTotalPiasters, 20000);
    });

    test('QuoteResult parses when slotId is provided directly at root', () {
      final jsonWithRootSlotId = {
        'slotId': '2026-10-15_1100',
        'items': [],
        'visitorCount': 1,
        'subtotalPiasters': 15000,
        'discountPiasters': 5000,
        'totalPiasters': 10000,
        'currency': 'EGP',
      };

      final quote = QuoteResult.fromJson(jsonWithRootSlotId);
      expect(quote.slotId, '2026-10-15_1100');
      expect(quote.subtotalPiasters, 15000);
      expect(quote.discountPiasters, 5000);
      expect(quote.totalPiasters, 10000);
    });

    test('QuoteResult throws FormatException when slot identifier is missing entirely', () {
      final invalidJson = {
        'items': [],
        'visitorCount': 1,
        'totalPiasters': 10000,
      };

      expect(
        () => QuoteResult.fromJson(invalidJson),
        throwsA(isA<FormatException>()),
      );
    });

    test('HoldResult deserializes actual Worker hold response properly', () {
      final workerHoldResponse = {
        'replayed': false,
        'hold': {
          'bookingId': '550e8400-e29b-41d4-a716-446655440000',
          'status': 'pending',
          'slotId': '2026-10-15_1100',
          'visitorCount': 2,
          'totalPiasters': 20000,
          'currency': 'EGP',
          'holdExpiresAt': 1728950600,
          'items': [
            {
              'ticketTypeId': 'egyptian_adult',
              'nameAr': 'مصري - بالغ',
              'nameEn': 'Egyptian - Adult',
              'quantity': 2,
              'unitPricePiasters': 10000,
              'lineTotalPiasters': 20000,
            }
          ],
        },
      };

      final hold = HoldResult.fromJson(workerHoldResponse);
      expect(hold.bookingId, '550e8400-e29b-41d4-a716-446655440000');
      expect(hold.status, 'pending');
      expect(hold.slotId, '2026-10-15_1100');
      expect(hold.visitorCount, 2);
      expect(hold.totalPiasters, 20000);
      expect(hold.totalEgp, 200.0);
      expect(hold.holdExpiresAt, 1728950600);
      expect(hold.replayed, isFalse);
    });

    test('HoldResult throws FormatException when required fields are missing', () {
      expect(
        () => HoldResult.fromJson({'status': 'pending', 'slotId': 's1'}),
        throwsA(isA<FormatException>()),
      );
      expect(
        () => HoldResult.fromJson({'bookingId': 'b1', 'status': 'pending'}),
        throwsA(isA<FormatException>()),
      );
    });
  });
}
