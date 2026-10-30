import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'user_ticket.dart';

/// Signature for loaders that return the signed-in user's tickets.
typedef UserTicketsLoader = Future<List<UserTicket>> Function();

/// Sorts the user's tickets from the latest visit date to the earliest.
int compareUserTicketsByVisitDateDescending(UserTicket a, UserTicket b) {
  final dateA = a.visitDate;
  final dateB = b.visitDate;
  if (dateA == null && dateB == null) return 0;
  if (dateA == null) return 1;
  if (dateB == null) return -1;
  return dateB.compareTo(dateA);
}

/// Loads the tickets/bookings of the currently signed-in user.
abstract interface class UserTicketsRepository {
  Future<List<UserTicket>> fetchUserTickets();
}

/// Reads the user's confirmed bookings from the Worker/D1 API
/// (`GET /api/bookings/my`), which is the source of truth for bookings.
///
/// Uses the same wiring as the booking checkout flow: local worker base
/// URL + the Firebase ID token of the signed-in user. Unavailable backend
/// state is treated as "no tickets" instead of failing the Home screen.
class WorkerUserTicketsRepository implements UserTicketsRepository {
  WorkerUserTicketsRepository({
    Dio? dio,
    this.baseUrl = defaultWorkerBaseUrl,
    Future<String?> Function()? tokenProvider,
  }) : dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 10),
                receiveTimeout: const Duration(seconds: 10),
              ),
            ),
        tokenProvider = tokenProvider ?? _defaultTokenProvider;

  static const String defaultWorkerBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://127.0.0.1:8787',
  );

  final Dio dio;
  final String baseUrl;
  final Future<String?> Function()? tokenProvider;

  static Future<String?> _defaultTokenProvider() async {
    try {
      return await FirebaseAuth.instance.currentUser?.getIdToken(true);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<List<UserTicket>> fetchUserTickets() async {
    try {
      final token = tokenProvider == null ? null : await tokenProvider!();
      if (token == null || token.isEmpty) return const <UserTicket>[];

      final response = await dio.get<dynamic>(
        '$baseUrl/api/bookings/my',
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
          responseType: ResponseType.json,
        ),
      );

      final data = response.data;
      final rawBookings = (data is Map) ? data['bookings'] : null;
      if (rawBookings is! List) return const <UserTicket>[];

      final tickets = rawBookings
          .whereType<Map>()
          .map(
            (booking) => UserTicket.fromWorkerJson(
              Map<String, dynamic>.from(booking),
            ),
          )
          .toList();
      tickets.sort(compareUserTicketsByVisitDateDescending);
      return tickets;
    } catch (_) {
      // Backend unreachable, 401/_invalid token, etc.; the Home screen
      // then shows the localized empty state.
      return const <UserTicket>[];
    }
  }
}

/// Reads the user's own bookings from Firestore.
///
/// Kept as a fallback repository; bookings written by the backend worker
/// live in D1, so the default loader uses [WorkerUserTicketsRepository].
class FirestoreUserTicketsRepository implements UserTicketsRepository {
  const FirestoreUserTicketsRepository();

  static const String _collection = 'bookings';

  @override
  Future<List<UserTicket>> fetchUserTickets() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return const <UserTicket>[];

      final snapshot = await FirebaseFirestore.instance
          .collection(_collection)
          .where('userId', isEqualTo: user.uid)
          .get();

      final tickets = snapshot.docs.map(UserTicket.fromFirestore).toList();
      tickets.sort(compareUserTicketsByVisitDateDescending);
      return tickets;
    } catch (_) {
      // Firebase is not initialized (e.g. widget tests) or the read was
      // denied; the Home screen then shows the localized empty state.
      return const <UserTicket>[];
    }
  }
}

/// Default loader used by the Home screen when none is injected.
Future<List<UserTicket>> loadUserTickets() {
  return WorkerUserTicketsRepository().fetchUserTickets();
}
