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
  });
}
