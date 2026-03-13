class PricingRuleResponse {
  final String id;
  final String courtId;
  final String name;
  final String ratePerHour;
  final bool isPeak;
  final dynamic peakWindows;
  final String discountPercent;
  final String guestSurcharge;
  final bool isActive;
  final String effectiveFrom;
  final String? effectiveTo;
  final String createdAt;
  final String updatedAt;

  const PricingRuleResponse({
    required this.id,
    required this.courtId,
    required this.name,
    required this.ratePerHour,
    required this.isPeak,
    this.peakWindows,
    required this.discountPercent,
    required this.guestSurcharge,
    required this.isActive,
    required this.effectiveFrom,
    this.effectiveTo,
    required this.createdAt,
    required this.updatedAt,
  });

  factory PricingRuleResponse.fromJson(Map<String, dynamic> json) {
    return PricingRuleResponse(
      id: json['id'] as String,
      courtId: json['court_id'] as String,
      name: json['name'] as String,
      ratePerHour: json['rate_per_hour'] as String,
      isPeak: json['is_peak'] as bool,
      peakWindows: json['peak_windows'],
      discountPercent: json['discount_percent'] as String,
      guestSurcharge: json['guest_surcharge'] as String,
      isActive: json['is_active'] as bool,
      effectiveFrom: json['effective_from'] as String,
      effectiveTo: json['effective_to'] as String?,
      createdAt: json['created_at'] as String,
      updatedAt: json['updated_at'] as String,
    );
  }
}

class BlockedSlotResponse {
  final String id;
  final String courtId;
  final String blockType;
  final String? date;
  final String? startDate;
  final String? endDate;
  final List<int> recurringDays;
  final String startTime;
  final String endTime;
  final String? reason;
  final String? createdBy;
  final String? createdByName;
  final bool notifyAffected;
  final String createdAt;

  const BlockedSlotResponse({
    required this.id,
    required this.courtId,
    required this.blockType,
    this.date,
    this.startDate,
    this.endDate,
    this.recurringDays = const [],
    required this.startTime,
    required this.endTime,
    this.reason,
    this.createdBy,
    this.createdByName,
    this.notifyAffected = false,
    required this.createdAt,
  });

  factory BlockedSlotResponse.fromJson(Map<String, dynamic> json) {
    return BlockedSlotResponse(
      id: json['id'] as String,
      courtId: json['court_id'] as String,
      blockType: json['block_type'] as String,
      date: json['date'] as String?,
      startDate: json['start_date'] as String?,
      endDate: json['end_date'] as String?,
      recurringDays: (json['recurring_days'] as List<dynamic>?)
              ?.map((e) => e as int)
              .toList() ??
          [],
      startTime: json['start_time'] as String,
      endTime: json['end_time'] as String,
      reason: json['reason'] as String?,
      createdBy: json['created_by'] as String?,
      createdByName: json['created_by_name'] as String?,
      notifyAffected: json['notify_affected'] as bool? ?? false,
      createdAt: json['created_at'] as String,
    );
  }
}

class PricingHistoryResponse {
  final String id;
  final String courtId;
  final String changedBy;
  final String changedByName;
  final dynamic previousRates;
  final dynamic newRates;
  final String changedAt;

  const PricingHistoryResponse({
    required this.id,
    required this.courtId,
    required this.changedBy,
    required this.changedByName,
    this.previousRates,
    this.newRates,
    required this.changedAt,
  });

  factory PricingHistoryResponse.fromJson(Map<String, dynamic> json) {
    return PricingHistoryResponse(
      id: json['id'] as String,
      courtId: json['court_id'] as String,
      changedBy: json['changed_by'] as String,
      changedByName: json['changed_by_name'] as String,
      previousRates: json['previous_rates'],
      newRates: json['new_rates'],
      changedAt: json['changed_at'] as String,
    );
  }
}
