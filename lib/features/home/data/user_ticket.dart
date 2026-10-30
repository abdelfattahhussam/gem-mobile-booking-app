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
    this.visitDateRaw,
    this.startTime,
    this.quantity,
    this.ticketTypeEn,
    this.ticketTypeAr,
    this.status,
    this.totalPiasters,
    this.currency,
    this.ticketToken,
    this.used,
    this.qrEligible,
    this.qrReason,
  });

  final String id;
  final DateTime? visitDate;

  /// Raw ISO visit date (`yyyy-MM-dd`) as stored in Worker/D1.
  final String? visitDateRaw;

  /// Slot start time (`HH:mm` in Cairo time) from Worker/D1.
  final String? startTime;

  /// Total visitor count of the booking.
  final int? quantity;
  final String? ticketTypeEn;
  final String? ticketTypeAr;
  final String? status;
  final int? totalPiasters;
  final String? currency;

  /// Server-issued ticket token; only set for CONFIRMED bookings.
  /// This is what the entry QR code encodes.
  final String? ticketToken;

  /// Whether the ticket has already been checked in (`used` from the
  /// Worker). Null when the source does not report it (legacy Firestore).
  final bool? used;

  /// Worker-computed QR eligibility (Cairo time). Null when the source
  /// does not report it; [hasEntryQr] then falls back to the status.
  final bool? qrEligible;

  /// Why the entry QR is disabled: `booking_cancelled`, `ticket_used` or
  /// `visit_ended` (or null while it is valid).
  final String? qrReason;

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

  /// Maps a booking from `GET /api/bookings/my` (Worker/D1, source of
  /// truth). Only confirmed bookings are returned by that endpoint; the
  /// card label uses the first item's ticket name and the quantity is the
  /// summed item quantities.
  factory UserTicket.fromWorkerJson(Map<String, dynamic> json) {
    String? nameEn;
    String? nameAr;
    var quantity = 0;
    final items = json['items'];
    if (items is List) {
      for (final rawItem in items) {
        if (rawItem is! Map) continue;
        final item = Map<String, dynamic>.from(rawItem);
        if (nameEn == null && nameAr == null) {
          nameEn = item['nameEn'] is String ? item['nameEn'] as String : null;
          nameAr = item['nameAr'] is String ? item['nameAr'] as String : null;
        }
        if (item['quantity'] is num) {
          quantity += (item['quantity'] as num).toInt();
        }
      }
    }
    final visitDate = json['visitDate'];
    return UserTicket(
      id: json['bookingId'] is String ? json['bookingId'] as String : '',
      visitDate: visitDate is String ? DateTime.tryParse(visitDate) : null,
      visitDateRaw: visitDate is String ? visitDate : null,
      startTime: json['startTime'] is String ? json['startTime'] as String : null,
      quantity: quantity > 0 ? quantity : null,
      ticketTypeEn: nameEn,
      ticketTypeAr: nameAr,
      status: json['status'] is String ? json['status'] as String : null,
      totalPiasters:
          json['totalPiasters'] is num
              ? (json['totalPiasters'] as num).toInt()
              : null,
      currency: json['currency'] is String ? json['currency'] as String : null,
      ticketToken:
           json['ticketToken'] is String ? json['ticketToken'] as String : null,
      used: json['used'] is bool ? json['used'] as bool : null,
      qrEligible: json['qrEligible'] is bool ? json['qrEligible'] as bool : null,
      qrReason:
          json['qrReason'] is String ? json['qrReason'] as String : null,
    );
  }

  /// Whether an entry QR may currently be shown. When the Worker reports
  /// explicit eligibility (`GET /api/bookings/my`) that decision —
  /// cancel/use/visit-end aware and computed in Cairo time — is trusted;
  /// legacy sources fall back to "confirmed with a server token".
  bool get hasEntryQr {
    if (ticketToken == null) return false;
    final eligible = qrEligible;
    return eligible ?? status == 'confirmed';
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
