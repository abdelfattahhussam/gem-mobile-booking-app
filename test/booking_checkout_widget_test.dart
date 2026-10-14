import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gem_mobile_booking_app/features/booking/models/booking_models.dart';
import 'package:gem_mobile_booking_app/features/booking/presentation/booking_checkout_page.dart';
import 'package:gem_mobile_booking_app/features/booking/services/booking_api_service.dart';
import 'package:qr_flutter/qr_flutter.dart';

class FakeBookingApiService extends BookingApiService {
  CatalogData? mockCatalog;
  QuoteResult? mockQuote;
  HoldResult? mockHold;
  PaymentInitiateResult? mockPaymentInitiate;
  PaymentStatusResult? mockPaymentStatus;

  FakeBookingApiService() : super(dio: Dio());

  @override
  Future<CatalogData> fetchCatalog() async {
    return mockCatalog ??
        CatalogData(
          ticketTypes: [
            const TicketType(
              id: 'eg_adult',
              nationalityCategory: 'egyptian',
              visitorType: 'adult',
              nameAr: 'مصر - بالغ',
              nameEn: 'Egyptian - Adult',
              descriptionAr: '',
              descriptionEn: '',
              pricePiasters: 20000,
              currency: 'EGP',
              requiresEligibilityProof: false,
              eligibilityNotesAr: '',
              eligibilityNotesEn: '',
            ),
          ],
          slots: [
            const VisitSlot(
              id: 'slot_1',
              date: '2026-10-15',
              startTime: '10:00',
              endTime: '12:00',
              capacity: 50,
              remaining: 25,
            ),
          ],
        );
  }

  @override
  Future<QuoteResult> getQuote({
    required String slotId,
    required List<Map<String, dynamic>> items,
  }) async {
    return mockQuote ??
        const QuoteResult(
          slotId: 'slot_1',
          visitorCount: 1,
          subtotalPiasters: 20000,
          discountPiasters: 0,
          totalPiasters: 20000,
          currency: 'EGP',
          items: [
            QuoteItemResult(
              ticketTypeId: 'eg_adult',
              nameAr: 'مصر - بالغ',
              nameEn: 'Egyptian - Adult',
              quantity: 1,
              unitPricePiasters: 20000,
              lineTotalPiasters: 20000,
            ),
          ],
        );
  }

  @override
  Future<HoldResult> createHold({
    required String slotId,
    required List<Map<String, dynamic>> items,
    required String idempotencyKey,
  }) async {
    return mockHold ??
        HoldResult(
          bookingId: 'gem_hold_abc123',
          status: 'pending',
          slotId: slotId,
          visitorCount: 1,
          totalPiasters: 20000,
          currency: 'EGP',
          holdExpiresAt:
              DateTime.now().add(const Duration(minutes: 10)).millisecondsSinceEpoch ~/
              1000,
        );
  }

  @override
  Future<PaymentInitiateResult> initiatePaymobPayment({
    required String bookingId,
    required CustomerBilling billingData,
    String? idempotencyKey,
  }) async {
    return mockPaymentInitiate ??
        PaymentInitiateResult(
          paymentAttemptId: 'att_xyz789',
          bookingId: bookingId,
          checkoutUrl:
              'https://accept.paymob.com/unifiedcheckout/?publicKey=test_pk&clientSecret=test_sec',
          clientSecret: 'test_sec',
          status: 'pending',
          amountPiasters: 20000,
          currency: 'EGP',
          holdExpiresAt:
              DateTime.now().add(const Duration(minutes: 10)).millisecondsSinceEpoch ~/
              1000,
        );
  }

  @override
  Future<PaymentStatusResult> getPaymentStatus(String paymentAttemptId) async {
    return mockPaymentStatus ??
        PaymentStatusResult(
          paymentAttemptId: paymentAttemptId,
          bookingId: 'gem_hold_abc123',
          paymentStatus: 'succeeded',
          bookingStatus: 'confirmed',
          amountPiasters: 20000,
          currency: 'EGP',
          holdExpiresAt:
              DateTime.now().add(const Duration(minutes: 10)).millisecondsSinceEpoch ~/
              1000,
          ticketToken:
              'test_verified_secure_token_64chars_abcdef0123456789abcdef0123456789',
        );
  }
}

void main() {
  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  testWidgets('BookingCheckoutPage loads catalog and creates hold', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    final fakeService = FakeBookingApiService();

    await tester.pumpWidget(
      MaterialApp(
        home: BookingCheckoutPage(apiService: fakeService),
      ),
    );

    // Initial loading state
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pumpAndSettle();

    // Catalog loaded
    expect(find.text('Grand Egyptian Museum'), findsOneWidget);
    expect(find.text('Egyptian - Adult'), findsOneWidget);
    expect(find.text('200.00 EGP'), findsOneWidget);
    expect(find.text('Review & Lock Hold'), findsOneWidget);

    // Tap Review & Lock Hold
    await tester.ensureVisible(find.text('Review & Lock Hold'));
    await tester.tap(find.text('Review & Lock Hold'));
    await tester.pumpAndSettle();

    // Hold status displayed
    expect(find.text('Hold Status'), findsOneWidget);
    expect(find.textContaining('gem_hold_abc123'), findsOneWidget);
    expect(find.text('Pay with Paymob (Test)'), findsOneWidget);

    // No QR image yet because payment has not been initiated/confirmed
    expect(find.byType(QrImageView), findsNothing);
  });

  testWidgets(
    'BookingCheckoutPage renders QR code ONLY when payment is confirmed',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final fakeService = FakeBookingApiService();

      await tester.pumpWidget(
        MaterialApp(
          home: BookingCheckoutPage(apiService: fakeService),
        ),
      );
      await tester.pumpAndSettle();

      // Lock hold
      await tester.ensureVisible(find.text('Review & Lock Hold'));
      await tester.tap(find.text('Review & Lock Hold'));
      await tester.pumpAndSettle();

      // Initiate Paymob payment
      await tester.ensureVisible(find.text('Pay with Paymob (Test)'));
      await tester.tap(find.text('Pay with Paymob (Test)'));
      await tester.pumpAndSettle();

      // Verify payment attempt section is displayed
      expect(find.text('Paymob Hosted Checkout'), findsOneWidget);
      expect(find.text('Verify Payment Status'), findsOneWidget);

      // Verify payment status (mock returns confirmed with ticket token)
      await tester.ensureVisible(find.text('Verify Payment Status'));
      await tester.tap(find.text('Verify Payment Status'));
      await tester.pumpAndSettle();

      // Confirmation screen rendered
      expect(find.text('Booking Confirmed!'), findsOneWidget);
      expect(find.textContaining('gem_hold_abc123'), findsOneWidget);

      // QR Image View must now be present with verified token
      expect(find.byType(QrImageView), findsOneWidget);
    },
  );

  testWidgets(
    'BookingCheckoutPage shows failure message and NO QR code on failed payment',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final fakeService = FakeBookingApiService();
      fakeService.mockPaymentStatus = PaymentStatusResult(
        paymentAttemptId: 'att_fail',
        bookingId: 'gem_hold_abc123',
        paymentStatus: 'failed',
        bookingStatus: 'pending',
        amountPiasters: 20000,
        currency: 'EGP',
        holdExpiresAt: DateTime.now().millisecondsSinceEpoch ~/ 1000,
        error: 'Card declined by issuing bank',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: BookingCheckoutPage(apiService: fakeService),
        ),
      );
      await tester.pumpAndSettle();

      // Lock hold & initiate payment
      await tester.ensureVisible(find.text('Review & Lock Hold'));
      await tester.tap(find.text('Review & Lock Hold'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Pay with Paymob (Test)'));
      await tester.tap(find.text('Pay with Paymob (Test)'));
      await tester.pumpAndSettle();

      // Verify status
      await tester.ensureVisible(find.text('Verify Payment Status'));
      await tester.tap(find.text('Verify Payment Status'));
      await tester.pumpAndSettle();

      // Payment failed state
      expect(find.text('Payment Failed'), findsOneWidget);
      expect(find.textContaining('Card declined'), findsOneWidget);

      // Strict requirement: NEVER show QR code on unconfirmed/failed payment
      expect(find.byType(QrImageView), findsNothing);
    },
  );

  testWidgets(
    'BookingCheckoutPage succeeds on Review & Lock Hold with real Worker payload (regression)',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final dio = Dio();
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            if (options.path.endsWith('/api/catalog')) {
              return handler.resolve(
                Response(
                  requestOptions: options,
                  statusCode: 200,
                  data: {
                    'ticketTypes': [
                      {
                        'id': 'eg_adult',
                        'nationalityCategory': 'egyptian',
                        'visitorType': 'adult',
                        'nameAr': 'مصر - بالغ',
                        'nameEn': 'Egyptian - Adult',
                        'descriptionAr': '',
                        'descriptionEn': '',
                        'pricePiasters': 20000,
                        'currency': 'EGP',
                        'requiresEligibilityProof': false,
                        'eligibilityNotesAr': '',
                        'eligibilityNotesEn': '',
                      },
                    ],
                    'slots': [
                      {
                        'id': 'slot_1',
                        'date': '2026-10-15',
                        'startTime': '10:00',
                        'endTime': '12:00',
                        'capacity': 50,
                        'remaining': 25,
                      },
                    ],
                  },
                ),
              );
            }
            if (options.path.endsWith('/api/bookings/quote')) {
              // Exact Worker payload with nested slot object and no root slotId
              return handler.resolve(
                Response(
                  requestOptions: options,
                  statusCode: 200,
                  data: {
                    'quote': {
                      'slot': {
                        'id': 'slot_1',
                        'date': '2026-10-15',
                        'startTime': '10:00',
                      },
                      'items': [
                        {
                          'ticketTypeId': 'eg_adult',
                          'nameAr': 'مصر - بالغ',
                          'nameEn': 'Egyptian - Adult',
                          'nationalityCategory': 'egyptian',
                          'visitorType': 'adult',
                          'quantity': 1,
                          'unitPricePiasters': 20000,
                          'lineTotalPiasters': 20000,
                          'requiresEligibilityProof': false,
                        }
                      ],
                      'visitorCount': 1,
                      'totalPiasters': 20000,
                      'currency': 'EGP',
                      'remainingCapacity': 25,
                      'reservesSeats': false,
                    },
                  },
                ),
              );
            }
            if (options.path.endsWith('/api/bookings/hold')) {
              return handler.resolve(
                Response(
                  requestOptions: options,
                  statusCode: 201,
                  data: {
                    'replayed': false,
                    'hold': {
                      'bookingId': 'gem_hold_regression_verified',
                      'status': 'pending',
                      'slotId': 'slot_1',
                      'visitorCount': 1,
                      'totalPiasters': 20000,
                      'currency': 'EGP',
                      'holdExpiresAt':
                          (DateTime.now().millisecondsSinceEpoch ~/ 1000) + 600,
                      'items': [
                        {
                          'ticketTypeId': 'eg_adult',
                          'nameAr': 'مصر - بالغ',
                          'nameEn': 'Egyptian - Adult',
                          'quantity': 1,
                          'unitPricePiasters': 20000,
                          'lineTotalPiasters': 20000,
                        }
                      ],
                    },
                  },
                ),
              );
            }
            return handler.next(options);
          },
        ),
      );

      final realApiService = BookingApiService(
        dio: dio,
        baseUrl: 'http://127.0.0.1:8787',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: BookingCheckoutPage(apiService: realApiService),
        ),
      );
      await tester.pumpAndSettle();

      // Ensure catalog loaded
      expect(find.text('Review & Lock Hold'), findsOneWidget);

      // Tap Review & Lock Hold
      await tester.ensureVisible(find.text('Review & Lock Hold'));
      await tester.tap(find.text('Review & Lock Hold'));
      await tester.pumpAndSettle();

      // Must NOT show "Failed to hold booking: type 'Null' is not a subtype of type 'String' in type cast"
      expect(find.textContaining('type \'Null\' is not a subtype of type \'String\''), findsNothing);
      expect(find.textContaining('Failed to hold booking'), findsNothing);

      // Verify hold was created and card rendered successfully
      expect(find.text('Hold Status'), findsOneWidget);
      expect(find.textContaining('gem_hold_regression_verified'), findsOneWidget);
      expect(find.text('Pay with Paymob (Test)'), findsOneWidget);
    },
  );
}
