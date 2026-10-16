import 'package:cloud_firestore/cloud_firestore.dart';

/// A booking/ticket belonging to the signed-in user.
///
/// Tickets are read from the user's own Firestore `bookings` documents
/// (see `firestore.rules`: visitors may read their own bookings only).
/// Field names are parsed defensively because bookings are written by the
/// backend worker and the document shape may evolve.
class UserTicket {
  const UserTicket({
    required this.id,
    this.visitDate,
    this.ticketTypeEn,
    this.ticketTypeAr,
    this.status,
    this.totalPiasters,
    this.currency,
  });

  final String id;
  final DateTime? visitDate;
  final String? ticketTypeEn;
  final String? ticketTypeAr;
  final String? status;
  final int? totalPiasters;
  final String? currency;

  factory UserTicket.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    return UserTicket.fromMap(doc.id, doc.data() ?? const <String, dynamic>{});
  }

  factory UserTicket.fromMap(String id, Map<String, dynamic> data) {
    return UserTicket(
      id: id,
      visitDate: _parseDate(data),
      ticketTypeEn: _firstString(data, const [
        'ticketTypeNameEn',
        'ticketTypeEn',
        'nameEn',
        'ticketType',
      ]),
      ticketTypeAr: _firstString(data, const [
        'ticketTypeNameAr',
        'ticketTypeAr',
        'nameAr',
      ]),
      status: _firstString(data, const ['status', 'bookingStatus']),
      totalPiasters: _firstInt(data, const ['totalPiasters', 'total_piasters']),
      currency: _firstString(data, const ['currency']),
    );
  }

  double? get totalEgp =>
      totalPiasters == null ? null : totalPiasters! / 100.0;

  static DateTime? _parseDate(Map<String, dynamic> data) {
    const keys = ['visitDate', 'visit_date', 'slotDate', 'date'];
    for (final key in keys) {
      final value = data[key];
      if (value is Timestamp) return value.toDate();
      if (value is DateTime) return value;
      if (value is String) {
        final parsed = DateTime.tryParse(value);
        if (parsed != null) return parsed;
      }
    }
    return null;
  }

  static String? _firstString(Map<String, dynamic> data, List<String> keys) {
    for (final key in keys) {
      final value = data[key];
      if (value is String && value.isNotEmpty) return value;
    }
    return null;
  }

  static int? _firstInt(Map<String, dynamic> data, List<String> keys) {
    for (final key in keys) {
      final value = data[key];
      if (value is num) return value.toInt();
    }
    return null;
  }
}
