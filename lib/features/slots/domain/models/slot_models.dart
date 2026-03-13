enum SlotStatus { free, past, locked, blocked, occupied }

SlotStatus slotStatusFromString(String s) {
  switch (s) {
    case 'FREE':
      return SlotStatus.free;
    case 'PAST':
      return SlotStatus.past;
    case 'LOCKED':
      return SlotStatus.locked;
    case 'BLOCKED':
      return SlotStatus.blocked;
    case 'OCCUPIED':
      return SlotStatus.occupied;
    default:
      return SlotStatus.free;
  }
}

class PricePreview {
  final String ratePerHour;
  final bool isPeak;
  final String rateType;
  final String finalAmount;
  final String? discountPercent;
  final String? guestSurcharge;

  const PricePreview({
    required this.ratePerHour,
    required this.isPeak,
    required this.rateType,
    required this.finalAmount,
    this.discountPercent,
    this.guestSurcharge,
  });

  factory PricePreview.fromJson(Map<String, dynamic> json) {
    return PricePreview(
      ratePerHour: json['rate_per_hour'] as String,
      isPeak: json['is_peak'] as bool,
      rateType: json['rate_type'] as String,
      finalAmount: json['final_amount'] as String,
      discountPercent: json['discount_percent'] as String?,
      guestSurcharge: json['guest_surcharge'] as String?,
    );
  }
}

class Slot {
  final String startTime;
  final String endTime;
  final SlotStatus status;
  final int? lockedUntil;
  final String? bookingId;
  final String? bookedBy;
  final bool isMyBooking;
  final String? reason;
  final PricePreview? pricePreview;

  const Slot({
    required this.startTime,
    required this.endTime,
    required this.status,
    this.lockedUntil,
    this.bookingId,
    this.bookedBy,
    this.isMyBooking = false,
    this.reason,
    this.pricePreview,
  });

  factory Slot.fromJson(Map<String, dynamic> json) {
    return Slot(
      startTime: json['start_time'] as String,
      endTime: json['end_time'] as String,
      status: slotStatusFromString(json['status'] as String),
      lockedUntil: json['locked_until'] as int?,
      bookingId: json['booking_id'] as String?,
      bookedBy: json['booked_by'] as String?,
      isMyBooking: json['is_my_booking'] as bool? ?? false,
      reason: json['reason'] as String?,
      pricePreview: json['price_preview'] != null
          ? PricePreview.fromJson(
              json['price_preview'] as Map<String, dynamic>)
          : null,
    );
  }
}

class CourtSlots {
  final String courtId;
  final String courtName;
  final String displayName;
  final List<Slot> slots;

  const CourtSlots({
    required this.courtId,
    required this.courtName,
    required this.displayName,
    required this.slots,
  });

  factory CourtSlots.fromJson(Map<String, dynamic> json) {
    return CourtSlots(
      courtId: json['court_id'] as String,
      courtName: json['court_name'] as String,
      displayName: json['display_name'] as String,
      slots: (json['slots'] as List<dynamic>)
          .map((e) => Slot.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class AvailabilityGrid {
  final String date;
  final List<CourtSlots> courts;

  const AvailabilityGrid({required this.date, required this.courts});

  factory AvailabilityGrid.fromJson(Map<String, dynamic> json) {
    return AvailabilityGrid(
      date: json['date'] as String,
      courts: (json['courts'] as List<dynamic>)
          .map((e) => CourtSlots.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class LockSlotResponse {
  final bool locked;
  final int lockedUntil;
  final int expiresIn;

  const LockSlotResponse({
    required this.locked,
    required this.lockedUntil,
    required this.expiresIn,
  });

  factory LockSlotResponse.fromJson(Map<String, dynamic> json) {
    return LockSlotResponse(
      locked: json['locked'] as bool,
      lockedUntil: json['locked_until'] as int,
      expiresIn: json['expires_in'] as int,
    );
  }
}
