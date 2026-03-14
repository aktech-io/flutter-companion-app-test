import '../../../players/domain/models/player_models.dart';

enum BookingStatus { pendingPayment, confirmed, cancelled, completed, noShow }

BookingStatus bookingStatusFromString(String s) {
  switch (s) {
    case 'CONFIRMED':
      return BookingStatus.confirmed;
    case 'PENDING_PAYMENT':
      return BookingStatus.pendingPayment;
    case 'CANCELLED':
      return BookingStatus.cancelled;
    case 'COMPLETED':
      return BookingStatus.completed;
    case 'NO_SHOW':
      return BookingStatus.noShow;
    default:
      return BookingStatus.pendingPayment;
  }
}

String bookingStatusToString(BookingStatus s) {
  switch (s) {
    case BookingStatus.confirmed:
      return 'CONFIRMED';
    case BookingStatus.pendingPayment:
      return 'PENDING_PAYMENT';
    case BookingStatus.cancelled:
      return 'CANCELLED';
    case BookingStatus.completed:
      return 'COMPLETED';
    case BookingStatus.noShow:
      return 'NO_SHOW';
  }
}

enum PaymentStatus { pending, paid, failed }

PaymentStatus paymentStatusFromString(String s) {
  switch (s) {
    case 'PAID':
      return PaymentStatus.paid;
    case 'FAILED':
      return PaymentStatus.failed;
    default:
      return PaymentStatus.pending;
  }
}

class BookingResponse {
  final String id;
  final String bookingRef;
  final String userId;
  final String courtId;
  final String courtName;
  final String? courtDisplayName;
  final String date;
  final String startTime;
  final String endTime;
  final int durationHours;
  final BookingStatus status;
  final String totalAmount;
  final String discountAmount;
  final String finalAmount;
  final String rateType;
  final List<String> guestNames;
  final int guestCount;
  final List<BookingPlayer> players;
  final String? coachId;
  final String? coachName;
  final String? coachingFee;
  final PaymentStatus? paymentStatus;
  final String createdAt;

  const BookingResponse({
    required this.id,
    required this.bookingRef,
    required this.userId,
    required this.courtId,
    required this.courtName,
    this.courtDisplayName,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.durationHours,
    required this.status,
    required this.totalAmount,
    required this.discountAmount,
    required this.finalAmount,
    required this.rateType,
    required this.guestNames,
    required this.guestCount,
    this.players = const [],
    this.coachId,
    this.coachName,
    this.coachingFee,
    this.paymentStatus,
    required this.createdAt,
  });

  factory BookingResponse.fromJson(Map<String, dynamic> json) {
    return BookingResponse(
      id: json['id'] as String,
      bookingRef: json['booking_ref'] as String,
      userId: json['user_id'] as String,
      courtId: json['court_id'] as String,
      courtName: json['court_name'] as String,
      courtDisplayName: json['court_display_name'] as String?,
      date: json['date'] as String,
      startTime: json['start_time'] as String,
      endTime: json['end_time'] as String,
      durationHours: json['duration_hours'] as int,
      status: bookingStatusFromString(json['status'] as String),
      totalAmount: json['total_amount'] as String,
      discountAmount: json['discount_amount'] as String,
      finalAmount: json['final_amount'] as String,
      rateType: json['rate_type'] as String,
      guestNames: (json['guest_names'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      guestCount: json['guest_count'] as int,
      players: (json['players'] as List<dynamic>?)
              ?.map(
                  (e) => BookingPlayer.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      coachId: json['coach_id'] as String?,
      coachName: json['coach_name'] as String?,
      coachingFee: json['coaching_fee'] as String?,
      paymentStatus: json['payment_status'] != null
          ? paymentStatusFromString(json['payment_status'] as String)
          : null,
      createdAt: json['created_at'] as String,
    );
  }
}

class BookingDetailResponse extends BookingResponse {
  final String? userFullName;
  final String? eaEmployeeId;
  final String? profilePhotoUrl;
  final String? telebirrRef;
  final String? paymentAmount;
  final String? qrCodeToken;
  final String? adminNotes;

  const BookingDetailResponse({
    required super.id,
    required super.bookingRef,
    required super.userId,
    required super.courtId,
    required super.courtName,
    super.courtDisplayName,
    required super.date,
    required super.startTime,
    required super.endTime,
    required super.durationHours,
    required super.status,
    required super.totalAmount,
    required super.discountAmount,
    required super.finalAmount,
    required super.rateType,
    required super.guestNames,
    required super.guestCount,
    super.players,
    super.coachId,
    super.coachName,
    super.coachingFee,
    super.paymentStatus,
    required super.createdAt,
    this.userFullName,
    this.eaEmployeeId,
    this.profilePhotoUrl,
    this.telebirrRef,
    this.paymentAmount,
    this.qrCodeToken,
    this.adminNotes,
  });

  factory BookingDetailResponse.fromJson(Map<String, dynamic> json) {
    return BookingDetailResponse(
      id: json['id'] as String,
      bookingRef: json['booking_ref'] as String,
      userId: json['user_id'] as String,
      courtId: json['court_id'] as String,
      courtName: json['court_name'] as String,
      courtDisplayName: json['court_display_name'] as String?,
      date: json['date'] as String,
      startTime: json['start_time'] as String,
      endTime: json['end_time'] as String,
      durationHours: json['duration_hours'] as int,
      status: bookingStatusFromString(json['status'] as String),
      totalAmount: json['total_amount'] as String,
      discountAmount: json['discount_amount'] as String,
      finalAmount: json['final_amount'] as String,
      rateType: json['rate_type'] as String,
      guestNames: (json['guest_names'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      guestCount: json['guest_count'] as int,
      players: (json['players'] as List<dynamic>?)
              ?.map(
                  (e) => BookingPlayer.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      coachId: json['coach_id'] as String?,
      coachName: json['coach_name'] as String?,
      coachingFee: json['coaching_fee'] as String?,
      paymentStatus: json['payment_status'] != null
          ? paymentStatusFromString(json['payment_status'] as String)
          : null,
      createdAt: json['created_at'] as String,
      userFullName: json['user_full_name'] as String?,
      eaEmployeeId: json['ea_employee_id'] as String?,
      profilePhotoUrl: json['profile_photo_url'] as String?,
      telebirrRef: json['telebirr_ref'] as String?,
      paymentAmount: json['payment_amount'] as String?,
      qrCodeToken: json['qr_code_token'] as String?,
      adminNotes: json['admin_notes'] as String?,
    );
  }
}

class CreateBookingResult {
  final BookingResponse booking;
  final String? paymentRef;
  final int? lockExpiresAt;

  const CreateBookingResult({
    required this.booking,
    this.paymentRef,
    this.lockExpiresAt,
  });

  factory CreateBookingResult.fromJson(Map<String, dynamic> json) {
    return CreateBookingResult(
      booking:
          BookingResponse.fromJson(json['booking'] as Map<String, dynamic>),
      paymentRef: json['payment_ref'] as String?,
      lockExpiresAt: json['lock_expires_at'] as int?,
    );
  }
}
