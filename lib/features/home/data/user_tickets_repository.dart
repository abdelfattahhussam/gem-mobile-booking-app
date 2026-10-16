import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'user_ticket.dart';

/// Signature for loaders that return the signed-in user's tickets.
typedef UserTicketsLoader = Future<List<UserTicket>> Function();

/// Loads the tickets/bookings of the currently signed-in user.
abstract interface class UserTicketsRepository {
  Future<List<UserTicket>> fetchUserTickets();
}

/// Reads the user's own bookings from Firestore.
///
/// `firestore.rules` allows visitors to read only their own `bookings`
/// documents. Guests and users without bookings get an empty list; any
/// unavailable Firebase state is treated as "no tickets" instead of failing
/// the Home screen.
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
      tickets.sort(_byVisitDateDescending);
      return tickets;
    } catch (_) {
      // Firebase is not initialized (e.g. widget tests) or the read was
      // denied; the Home screen then shows the localized empty state.
      return const <UserTicket>[];
    }
  }

  static int _byVisitDateDescending(UserTicket a, UserTicket b) {
    final dateA = a.visitDate;
    final dateB = b.visitDate;
    if (dateA == null && dateB == null) return 0;
    if (dateA == null) return 1;
    if (dateB == null) return -1;
    return dateB.compareTo(dateA);
  }
}

/// Default loader used by the Home screen when none is injected.
Future<List<UserTicket>> loadUserTickets() {
  return const FirestoreUserTicketsRepository().fetchUserTickets();
}
