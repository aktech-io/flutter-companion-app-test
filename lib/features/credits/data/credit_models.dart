class CreditBalanceResponse {
  final String userId;
  final String creditBalance;
  final String totalCredited;
  final String totalDebited;
  final String updatedAt;

  const CreditBalanceResponse({
    required this.userId,
    required this.creditBalance,
    required this.totalCredited,
    required this.totalDebited,
    required this.updatedAt,
  });

  factory CreditBalanceResponse.fromJson(Map<String, dynamic> json) {
    return CreditBalanceResponse(
      userId: json['user_id'] as String,
      creditBalance: json['balance'] as String,
      totalCredited: json['total_credited'] as String,
      totalDebited: json['total_debited'] as String,
      updatedAt: json['updated_at'] as String,
    );
  }
}

enum CreditTxType { refund, bookingPayment, adminAdjustment, expiry }

CreditTxType creditTxTypeFromString(String s) {
  switch (s) {
    case 'REFUND':
      return CreditTxType.refund;
    case 'BOOKING_PAYMENT':
      return CreditTxType.bookingPayment;
    case 'ADMIN_ADJUSTMENT':
      return CreditTxType.adminAdjustment;
    case 'EXPIRY':
      return CreditTxType.expiry;
    default:
      return CreditTxType.adminAdjustment;
  }
}

class CreditTransaction {
  final String id;
  final String userId;
  final CreditTxType txType;
  final String amount;
  final String balanceAfter;
  final String? bookingId;
  final String? paymentId;
  final String description;
  final String? createdBy;
  final String createdAt;

  const CreditTransaction({
    required this.id,
    required this.userId,
    required this.txType,
    required this.amount,
    required this.balanceAfter,
    this.bookingId,
    this.paymentId,
    required this.description,
    this.createdBy,
    required this.createdAt,
  });

  factory CreditTransaction.fromJson(Map<String, dynamic> json) {
    return CreditTransaction(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      txType: creditTxTypeFromString(json['tx_type'] as String),
      amount: json['amount'] as String,
      balanceAfter: json['balance_after'] as String,
      bookingId: json['booking_id'] as String?,
      paymentId: json['payment_id'] as String?,
      description: json['description'] as String,
      createdBy: json['created_by'] as String?,
      createdAt: json['created_at'] as String,
    );
  }

  bool get isCredit {
    final val = double.tryParse(amount) ?? 0;
    return val > 0;
  }
}
