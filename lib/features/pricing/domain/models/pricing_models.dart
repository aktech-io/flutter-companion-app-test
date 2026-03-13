class SlotBreakdown {
  final String startTime;
  final String endTime;
  final String rate;
  final bool isPeak;

  const SlotBreakdown({
    required this.startTime,
    required this.endTime,
    required this.rate,
    required this.isPeak,
  });

  factory SlotBreakdown.fromJson(Map<String, dynamic> json) {
    return SlotBreakdown(
      startTime: json['start_time'] as String,
      endTime: json['end_time'] as String,
      rate: json['rate'] as String,
      isPeak: json['is_peak'] as bool,
    );
  }
}

class PriceResult {
  final String ratePerHour;
  final bool isPeak;
  final String rateType;
  final String subtotal;
  final String discountPercent;
  final String discountAmount;
  final String guestSurcharge;
  final String guestTotal;
  final String finalAmount;
  final List<SlotBreakdown> breakdown;
  final String? ruleName;

  const PriceResult({
    required this.ratePerHour,
    required this.isPeak,
    required this.rateType,
    required this.subtotal,
    required this.discountPercent,
    required this.discountAmount,
    required this.guestSurcharge,
    required this.guestTotal,
    required this.finalAmount,
    required this.breakdown,
    this.ruleName,
  });

  factory PriceResult.fromJson(Map<String, dynamic> json) {
    return PriceResult(
      ratePerHour: json['rate_per_hour'] as String,
      isPeak: json['is_peak'] as bool,
      rateType: json['rate_type'] as String,
      subtotal: json['subtotal'] as String,
      discountPercent: json['discount_percent'] as String,
      discountAmount: json['discount_amount'] as String,
      guestSurcharge: json['guest_surcharge'] as String,
      guestTotal: json['guest_total'] as String,
      finalAmount: json['final_amount'] as String,
      breakdown: (json['breakdown'] as List<dynamic>?)
              ?.map((e) => SlotBreakdown.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      ruleName: json['rule_name'] as String?,
    );
  }
}
