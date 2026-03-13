/// Base payment response matching backend PaymentResponse DTO.
class PaymentResponse {
  final String id;
  final String paymentRef;
  final String bookingId;
  final String amount;
  final String currency;
  final String status;
  final String? telebirrRef;
  final String initiatedAt;
  final String? confirmedAt;
  final String? failedAt;
  final String? failureReason;
  final String? refundStatus;
  final String refundAmount;

  const PaymentResponse({
    required this.id,
    required this.paymentRef,
    required this.bookingId,
    required this.amount,
    required this.currency,
    required this.status,
    this.telebirrRef,
    required this.initiatedAt,
    this.confirmedAt,
    this.failedAt,
    this.failureReason,
    this.refundStatus,
    required this.refundAmount,
  });

  factory PaymentResponse.fromJson(Map<String, dynamic> json) {
    return PaymentResponse(
      id: json['id'] as String,
      paymentRef: json['payment_ref'] as String,
      bookingId: json['booking_id'] as String,
      amount: json['amount'] as String,
      currency: json['currency'] as String,
      status: json['status'] as String,
      telebirrRef: json['telebirr_ref'] as String?,
      initiatedAt: json['initiated_at'] as String,
      confirmedAt: json['confirmed_at'] as String?,
      failedAt: json['failed_at'] as String?,
      failureReason: json['failure_reason'] as String?,
      refundStatus: json['refund_status'] as String?,
      refundAmount: json['refund_amount'] as String? ?? '0.00',
    );
  }
}

/// Transaction response for member view (extends PaymentResponse fields).
class TransactionResponse extends PaymentResponse {
  final String bookingRef;
  final String bookingDate;
  final String courtName;

  const TransactionResponse({
    required super.id,
    required super.paymentRef,
    required super.bookingId,
    required super.amount,
    required super.currency,
    required super.status,
    super.telebirrRef,
    required super.initiatedAt,
    super.confirmedAt,
    super.failedAt,
    super.failureReason,
    super.refundStatus,
    required super.refundAmount,
    required this.bookingRef,
    required this.bookingDate,
    required this.courtName,
  });

  factory TransactionResponse.fromJson(Map<String, dynamic> json) {
    return TransactionResponse(
      id: json['id'] as String,
      paymentRef: json['payment_ref'] as String,
      bookingId: json['booking_id'] as String,
      amount: json['amount'] as String,
      currency: json['currency'] as String,
      status: json['status'] as String,
      telebirrRef: json['telebirr_ref'] as String?,
      initiatedAt: json['initiated_at'] as String,
      confirmedAt: json['confirmed_at'] as String?,
      failedAt: json['failed_at'] as String?,
      failureReason: json['failure_reason'] as String?,
      refundStatus: json['refund_status'] as String?,
      refundAmount: json['refund_amount'] as String? ?? '0.00',
      bookingRef: json['booking_ref'] as String,
      bookingDate: json['booking_date'] as String,
      courtName: json['court_name'] as String,
    );
  }
}

/// Admin payment response (extends PaymentResponse with user/booking info).
class AdminPaymentResponse extends PaymentResponse {
  final String userName;
  final String bookingRef;
  final String courtName;

  const AdminPaymentResponse({
    required super.id,
    required super.paymentRef,
    required super.bookingId,
    required super.amount,
    required super.currency,
    required super.status,
    super.telebirrRef,
    required super.initiatedAt,
    super.confirmedAt,
    super.failedAt,
    super.failureReason,
    super.refundStatus,
    required super.refundAmount,
    required this.userName,
    required this.bookingRef,
    required this.courtName,
  });

  factory AdminPaymentResponse.fromJson(Map<String, dynamic> json) {
    return AdminPaymentResponse(
      id: json['id'] as String,
      paymentRef: json['payment_ref'] as String,
      bookingId: json['booking_id'] as String,
      amount: json['amount'] as String,
      currency: json['currency'] as String,
      status: json['status'] as String,
      telebirrRef: json['telebirr_ref'] as String?,
      initiatedAt: json['initiated_at'] as String,
      confirmedAt: json['confirmed_at'] as String?,
      failedAt: json['failed_at'] as String?,
      failureReason: json['failure_reason'] as String?,
      refundStatus: json['refund_status'] as String?,
      refundAmount: json['refund_amount'] as String? ?? '0.00',
      userName: json['user_name'] as String,
      bookingRef: json['booking_ref'] as String,
      courtName: json['court_name'] as String,
    );
  }
}

/// Daily summary response for admin dashboard.
class DailySummaryResponse {
  final String date;
  final int successfulCount;
  final String successfulAmount;
  final int failedCount;
  final int refundCount;
  final String refundAmount;

  const DailySummaryResponse({
    required this.date,
    required this.successfulCount,
    required this.successfulAmount,
    required this.failedCount,
    required this.refundCount,
    required this.refundAmount,
  });

  factory DailySummaryResponse.fromJson(Map<String, dynamic> json) {
    return DailySummaryResponse(
      date: json['date'] as String,
      successfulCount: json['successful_count'] as int,
      successfulAmount: json['successful_amount'] as String,
      failedCount: json['failed_count'] as int,
      refundCount: json['refund_count'] as int,
      refundAmount: json['refund_amount'] as String,
    );
  }
}
