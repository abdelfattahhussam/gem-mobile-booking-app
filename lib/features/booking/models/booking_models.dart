class TicketType {
  final String id;
  final String nationalityCategory;
  final String visitorType;
  final String nameAr;
  final String nameEn;
  final String descriptionAr;
  final String descriptionEn;
  final int pricePiasters;
  final String currency;
  final bool requiresEligibilityProof;
  final String eligibilityNotesAr;
  final String eligibilityNotesEn;

  const TicketType({
    required this.id,
    required this.nationalityCategory,
    required this.visitorType,
    required this.nameAr,
    required this.nameEn,
    required this.descriptionAr,
    required this.descriptionEn,
    required this.pricePiasters,
    required this.currency,
    required this.requiresEligibilityProof,
    required this.eligibilityNotesAr,
    required this.eligibilityNotesEn,
  });

  factory TicketType.fromJson(Map<String, dynamic> json) {
    return TicketType(
      id: json['id'] as String,
      nationalityCategory: json['nationalityCategory'] as String? ?? 'general',
      visitorType: json['visitorType'] as String? ?? 'general',
      nameAr: json['nameAr'] as String? ?? '',
      nameEn: json['nameEn'] as String? ?? '',
      descriptionAr: json['descriptionAr'] as String? ?? '',
      descriptionEn: json['descriptionEn'] as String? ?? '',
      pricePiasters: (json['pricePiasters'] as num).toInt(),
      currency: json['currency'] as String? ?? 'EGP',
      requiresEligibilityProof:
          json['requiresEligibilityProof'] as bool? ?? false,
      eligibilityNotesAr: json['eligibilityNotesAr'] as String? ?? '',
      eligibilityNotesEn: json['eligibilityNotesEn'] as String? ?? '',
    );
  }

  double get priceEgp => pricePiasters / 100.0;
}

class VisitSlot {
  final String id;
  final String date;
  final String startTime;
  final String? endTime;
  final int capacity;
  final int remaining;

  const VisitSlot({
    required this.id,
    required this.date,
    required this.startTime,
    this.endTime,
    required this.capacity,
    required this.remaining,
  });

  factory VisitSlot.fromJson(Map<String, dynamic> json) {
    return VisitSlot(
      id: json['id'] as String,
      date: json['date'] as String,
      startTime: json['startTime'] as String,
      endTime: json['endTime'] as String?,
      capacity: (json['capacity'] as num).toInt(),
      remaining: (json['remaining'] as num).toInt(),
    );
  }

  String get timeLabel => endTime != null ? '$startTime - $endTime' : startTime;
}

class CatalogData {
  final List<TicketType> ticketTypes;
  final List<VisitSlot> slots;

  const CatalogData({required this.ticketTypes, required this.slots});

  factory CatalogData.fromJson(Map<String, dynamic> json) {
    return CatalogData(
      ticketTypes: (json['ticketTypes'] as List<dynamic>? ?? [])
          .map((e) => TicketType.fromJson(e as Map<String, dynamic>))
          .toList(),
      slots: (json['slots'] as List<dynamic>? ?? [])
          .map((e) => VisitSlot.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class QuoteItemResult {
  final String ticketTypeId;
  final String nameAr;
  final String nameEn;
  final int quantity;
  final int unitPricePiasters;
  final int lineTotalPiasters;

  const QuoteItemResult({
    required this.ticketTypeId,
    required this.nameAr,
    required this.nameEn,
    required this.quantity,
    required this.unitPricePiasters,
    required this.lineTotalPiasters,
  });

  factory QuoteItemResult.fromJson(Map<String, dynamic> json) {
    return QuoteItemResult(
      ticketTypeId: json['ticketTypeId'] as String,
      nameAr: json['nameAr'] as String? ?? '',
      nameEn: json['nameEn'] as String? ?? '',
      quantity: (json['quantity'] as num).toInt(),
      unitPricePiasters: (json['unitPricePiasters'] as num).toInt(),
      lineTotalPiasters: (json['lineTotalPiasters'] as num).toInt(),
    );
  }
}

class QuoteResult {
  final String slotId;
  final int visitorCount;
  final int subtotalPiasters;
  final int discountPiasters;
  final int totalPiasters;
  final String currency;
  final List<QuoteItemResult> items;

  const QuoteResult({
    required this.slotId,
    required this.visitorCount,
    required this.subtotalPiasters,
    required this.discountPiasters,
    required this.totalPiasters,
    required this.currency,
    required this.items,
  });

  factory QuoteResult.fromJson(Map<String, dynamic> json) {
    final rawSlotId = json['slotId'] ??
        (json['slot'] is Map
            ? (json['slot'] as Map<String, dynamic>)['id']
            : null) ??
        (json['slot'] is String ? json['slot'] : null) ??
        json['slot_id'];

    if (rawSlotId == null || (rawSlotId is String && rawSlotId.isEmpty)) {
      throw const FormatException('Missing required slotId in quote response');
    }

    final totalPiasters = (json['totalPiasters'] as num).toInt();
    final subtotalPiasters =
        (json['subtotalPiasters'] as num?)?.toInt() ?? totalPiasters;
    final discountPiasters =
        (json['discountPiasters'] as num?)?.toInt() ?? 0;

    return QuoteResult(
      slotId: rawSlotId as String,
      visitorCount: (json['visitorCount'] as num).toInt(),
      subtotalPiasters: subtotalPiasters,
      discountPiasters: discountPiasters,
      totalPiasters: totalPiasters,
      currency: json['currency'] as String? ?? 'EGP',
      items: (json['items'] as List<dynamic>? ?? [])
          .map((e) => QuoteItemResult.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  double get totalEgp => totalPiasters / 100.0;
}

class HoldResult {
  final String bookingId;
  final String status;
  final String slotId;
  final int visitorCount;
  final int totalPiasters;
  final String currency;
  final int holdExpiresAt; // Unix epoch seconds
  final bool replayed;

  const HoldResult({
    required this.bookingId,
    required this.status,
    required this.slotId,
    required this.visitorCount,
    required this.totalPiasters,
    required this.currency,
    required this.holdExpiresAt,
    this.replayed = false,
  });

  factory HoldResult.fromJson(Map<String, dynamic> json, {bool replayed = false}) {
    final hold = json['hold'] as Map<String, dynamic>? ?? json;
    final bookingId = (hold['bookingId'] ?? hold['booking_id']) as String?;
    if (bookingId == null || bookingId.isEmpty) {
      throw const FormatException('Missing required bookingId in hold response');
    }

    final rawSlotId = hold['slotId'] ??
        (hold['slot'] is Map
            ? (hold['slot'] as Map<String, dynamic>)['id']
            : null) ??
        (hold['slot'] is String ? hold['slot'] : null) ??
        hold['slot_id'];
    if (rawSlotId == null || (rawSlotId is String && rawSlotId.isEmpty)) {
      throw const FormatException('Missing required slotId in hold response');
    }

    return HoldResult(
      bookingId: bookingId,
      status: hold['status'] as String? ?? 'pending',
      slotId: rawSlotId as String,
      visitorCount: ((hold['visitorCount'] ?? hold['visitor_count']) as num).toInt(),
      totalPiasters: ((hold['totalPiasters'] ?? hold['total_piasters']) as num).toInt(),
      currency: hold['currency'] as String? ?? 'EGP',
      holdExpiresAt: ((hold['holdExpiresAt'] ?? hold['hold_expires_at']) as num).toInt(),
      replayed: json['replayed'] as bool? ?? replayed,
    );
  }

  double get totalEgp => totalPiasters / 100.0;
  DateTime get expiresDateTime =>
      DateTime.fromMillisecondsSinceEpoch(holdExpiresAt * 1000);
}

class CustomerBilling {
  final String firstName;
  final String lastName;
  final String email;
  final String phoneNumber;
  final String? street;
  final String? building;
  final String? floor;
  final String? apartment;
  final String? city;
  final String? country;

  const CustomerBilling({
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phoneNumber,
    this.street,
    this.building,
    this.floor,
    this.apartment,
    this.city,
    this.country = 'EGY',
  });

  Map<String, dynamic> toJson() {
    return {
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'phoneNumber': phoneNumber,
      if (street != null && street!.isNotEmpty) 'street': street,
      if (building != null && building!.isNotEmpty) 'building': building,
      if (floor != null && floor!.isNotEmpty) 'floor': floor,
      if (apartment != null && apartment!.isNotEmpty) 'apartment': apartment,
      if (city != null && city!.isNotEmpty) 'city': city,
      if (country != null && country!.isNotEmpty) 'country': country,
    };
  }
}

class PaymentInitiateResult {
  final String paymentAttemptId;
  final String bookingId;
  final String checkoutUrl;
  final String clientSecret;
  final String status;
  final int amountPiasters;
  final String currency;
  final int holdExpiresAt;
  final bool replayed;

  const PaymentInitiateResult({
    required this.paymentAttemptId,
    required this.bookingId,
    required this.checkoutUrl,
    required this.clientSecret,
    required this.status,
    required this.amountPiasters,
    required this.currency,
    required this.holdExpiresAt,
    this.replayed = false,
  });

  factory PaymentInitiateResult.fromJson(Map<String, dynamic> json) {
    return PaymentInitiateResult(
      paymentAttemptId: json['paymentAttemptId'] as String,
      bookingId: json['bookingId'] as String,
      checkoutUrl: json['checkoutUrl'] as String,
      clientSecret: json['clientSecret'] as String? ?? '',
      status: json['status'] as String? ?? 'pending',
      amountPiasters: (json['amountPiasters'] as num).toInt(),
      currency: json['currency'] as String? ?? 'EGP',
      holdExpiresAt: (json['holdExpiresAt'] as num).toInt(),
      replayed: json['replayed'] as bool? ?? false,
    );
  }

  double get amountEgp => amountPiasters / 100.0;
}

class PaymentStatusResult {
  final String paymentAttemptId;
  final String bookingId;
  final String paymentStatus; // pending, succeeded, failed
  final String bookingStatus; // pending, confirmed, expired
  final int amountPiasters;
  final String currency;
  final String? checkoutUrl;
  final int holdExpiresAt;
  final String? ticketToken;
  final String? error;

  const PaymentStatusResult({
    required this.paymentAttemptId,
    required this.bookingId,
    required this.paymentStatus,
    required this.bookingStatus,
    required this.amountPiasters,
    required this.currency,
    this.checkoutUrl,
    required this.holdExpiresAt,
    this.ticketToken,
    this.error,
  });

  factory PaymentStatusResult.fromJson(Map<String, dynamic> json) {
    return PaymentStatusResult(
      paymentAttemptId: json['paymentAttemptId'] as String,
      bookingId: json['bookingId'] as String,
      paymentStatus: json['paymentStatus'] as String? ?? 'pending',
      bookingStatus: json['bookingStatus'] as String? ?? 'pending',
      amountPiasters: (json['amountPiasters'] as num).toInt(),
      currency: json['currency'] as String? ?? 'EGP',
      checkoutUrl: json['checkoutUrl'] as String?,
      holdExpiresAt: (json['holdExpiresAt'] as num).toInt(),
      ticketToken: json['ticketToken'] as String?,
      error: json['error'] as String?,
    );
  }

  bool get isConfirmed =>
      bookingStatus == 'confirmed' &&
      ticketToken != null &&
      ticketToken!.isNotEmpty;

  bool get isFailed => paymentStatus == 'failed';
  bool get isExpired => bookingStatus == 'expired';
  bool get isPending =>
      paymentStatus == 'pending' && bookingStatus != 'expired';

  double get amountEgp => amountPiasters / 100.0;
}
