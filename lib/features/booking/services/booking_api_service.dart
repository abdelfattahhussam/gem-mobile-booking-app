import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/booking_models.dart';

class BookingApiService {
  final Dio dio;
  final String baseUrl;
  final Future<String?> Function()? tokenProvider;

  BookingApiService({
    required this.dio,
    this.baseUrl = const String.fromEnvironment(
      'API_BASE_URL',
      defaultValue: 'http://127.0.0.1:8787',
    ),
    this.tokenProvider,
  });

  /// Default wiring used outside the checkout flow (e.g. ticket details):
  /// local worker base URL + the signed-in user's Firebase ID token.
  factory BookingApiService.defaultInstance() {
    return BookingApiService(
      dio: Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
        ),
      ),
      tokenProvider: () async {
        try {
          return await FirebaseAuth.instance.currentUser?.getIdToken(true);
        } catch (_) {
          return null;
        }
      },
    );
  }

  Future<Map<String, String>> _authHeaders() async {
    final headers = <String, String>{
      'Content-Type': 'application/json; charset=utf-8',
    };
    if (tokenProvider != null) {
      final token = await tokenProvider!();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    return headers;
  }

  /// Fetches available ticket types and upcoming visit slots.
  Future<CatalogData> fetchCatalog() async {
    final response = await dio.get<dynamic>(
      '$baseUrl/api/catalog',
      options: Options(
        responseType: ResponseType.json,
        validateStatus: (s) => s != null && s < 500,
      ),
    );

    if (response.statusCode != 200 || response.data is! Map) {
      throw DioException(
        requestOptions: response.requestOptions,
        response: response,
        message: 'Failed to fetch catalog: ${response.statusCode}',
      );
    }

    return CatalogData.fromJson(response.data as Map<String, dynamic>);
  }

  /// Calculates a price quote for a chosen slot and tickets.
  Future<QuoteResult> getQuote({
    required String slotId,
    required List<Map<String, dynamic>> items,
  }) async {
    final headers = await _authHeaders();
    final response = await dio.post<dynamic>(
      '$baseUrl/api/bookings/quote',
      data: {'slotId': slotId, 'items': items},
      options: Options(
        headers: headers,
        responseType: ResponseType.json,
        validateStatus: (s) => s != null && s < 500,
      ),
    );

    if (response.statusCode != 200 || response.data is! Map) {
      final data = response.data;
      final error = (data is Map) ? data['error'] : 'Failed to calculate quote';
      throw Exception(error ?? 'Failed to calculate quote (${response.statusCode})');
    }

    final data = response.data as Map<String, dynamic>;
    final rawQuote = data['quote'];
    if (rawQuote is! Map) {
      throw const FormatException('Failed to calculate quote: missing quote object');
    }
    return QuoteResult.fromJson(Map<String, dynamic>.from(rawQuote));
  }

  /// Creates a temporary booking hold for the user.
  Future<HoldResult> createHold({
    required String slotId,
    required List<Map<String, dynamic>> items,
    required String idempotencyKey,
  }) async {
    final headers = await _authHeaders();
    final response = await dio.post<dynamic>(
      '$baseUrl/api/bookings/hold',
      data: {
        'slotId': slotId,
        'items': items,
        'idempotencyKey': idempotencyKey,
      },
      options: Options(
        headers: headers,
        responseType: ResponseType.json,
        validateStatus: (s) => s != null && s < 500,
      ),
    );

    if ((response.statusCode != 200 && response.statusCode != 201) ||
        response.data is! Map) {
      final data = response.data;
      final error = (data is Map) ? data['error'] : 'Failed to create hold';
      throw Exception(error ?? 'Failed to create hold (${response.statusCode})');
    }

    return HoldResult.fromJson(response.data as Map<String, dynamic>);
  }

  /// Initiates a Paymob Unified Hosted Checkout payment for a hold.
  Future<PaymentInitiateResult> initiatePaymobPayment({
    required String bookingId,
    required CustomerBilling billingData,
    String? idempotencyKey,
  }) async {
    final headers = await _authHeaders();
    final payload = <String, dynamic>{
      'bookingId': bookingId,
      'billingData': billingData.toJson(),
    };
    if (idempotencyKey != null) {
      payload['idempotencyKey'] = idempotencyKey;
    }

    final response = await dio.post<dynamic>(
      '$baseUrl/api/bookings/payment/initiate',
      data: payload,
      options: Options(
        headers: headers,
        responseType: ResponseType.json,
        validateStatus: (s) => s != null && s < 500,
      ),
    );

    if ((response.statusCode != 200 && response.statusCode != 201) ||
        response.data is! Map) {
      final data = response.data;
      final error =
          (data is Map) ? data['error'] : 'Failed to initiate payment';
      throw Exception(
        error ?? 'Failed to initiate payment (${response.statusCode})',
      );
    }

    return PaymentInitiateResult.fromJson(response.data as Map<String, dynamic>);
  }

  /// Queries the current payment & booking verification status.
  Future<PaymentStatusResult> getPaymentStatus(String paymentAttemptId) async {
    final headers = await _authHeaders();
    final response = await dio.get<dynamic>(
      '$baseUrl/api/bookings/payment/status',
      queryParameters: {'paymentAttemptId': paymentAttemptId},
      options: Options(
        headers: headers,
        responseType: ResponseType.json,
        validateStatus: (s) => s != null && s < 500,
      ),
    );

    if (response.statusCode != 200 || response.data is! Map) {
      final data = response.data;
      final error =
          (data is Map) ? data['error'] : 'Failed to query payment status';
      throw Exception(
        error ?? 'Failed to query payment status (${response.statusCode})',
      );
    }

    return PaymentStatusResult.fromJson(response.data as Map<String, dynamic>);
  }

  /// Cancels the user's own confirmed booking. The Worker verifies
  /// ownership, confirmation status, check-in state and the visit slot
  /// before allowing the cancellation.
  Future<void> cancelBooking({required String bookingId}) async {
    final headers = await _authHeaders();
    final response = await dio.post<dynamic>(
      '$baseUrl/api/bookings/cancel',
      data: {'bookingId': bookingId},
      options: Options(
        headers: headers,
        responseType: ResponseType.json,
        validateStatus: (s) => s != null && s < 500,
      ),
    );

    if (response.statusCode != 200 || response.data is! Map) {
      final data = response.data;
      final error = (data is Map) ? data['error'] : 'Failed to cancel booking';
      throw Exception(
        error ?? 'Failed to cancel booking (${response.statusCode})',
      );
    }
  }
}
