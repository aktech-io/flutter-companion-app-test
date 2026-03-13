import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_response.dart';
import '../../../core/network/dio_client.dart';
import '../domain/models/court_models.dart';
import '../domain/models/admin_court_models.dart';

class AdminCourtsService {
  final _client = DioClient.instance;

  Future<CourtResponse> createCourt({
    required String name,
    required String displayName,
    String? description,
    List<String>? photoUrls,
    required Map<String, dynamic> operatingHours,
  }) async {
    return _client.request(
      ApiEndpoints.adminCourts,
      method: 'POST',
      data: {
        'name': name,
        'display_name': displayName,
        if (description != null) 'description': description,
        if (photoUrls != null) 'photo_urls': photoUrls,
        'operating_hours': operatingHours,
      },
      fromJson: (data) =>
          CourtResponse.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<CourtResponse> updateCourt(
    String id, {
    String? displayName,
    String? description,
    String? status,
    Map<String, dynamic>? operatingHours,
  }) async {
    final body = <String, dynamic>{};
    if (displayName != null) body['display_name'] = displayName;
    if (description != null) body['description'] = description;
    if (status != null) body['status'] = status;
    if (operatingHours != null) body['operating_hours'] = operatingHours;

    return _client.request(
      ApiEndpoints.adminCourt(id),
      method: 'PUT',
      data: body,
      fromJson: (data) =>
          CourtResponse.fromJson(data as Map<String, dynamic>),
    );
  }

  // Pricing rules
  Future<PricingRuleResponse> createPricingRule(
    String courtId, {
    required String name,
    required String ratePerHour,
    required bool isPeak,
    dynamic peakWindows,
    String discountPercent = '0',
    String guestSurcharge = '0',
    required String effectiveFrom,
    String? effectiveTo,
  }) async {
    return _client.request(
      ApiEndpoints.adminCourtPricing(courtId),
      method: 'POST',
      data: {
        'name': name,
        'rate_per_hour': ratePerHour,
        'is_peak': isPeak,
        if (peakWindows != null) 'peak_windows': peakWindows,
        'discount_percent': discountPercent,
        'guest_surcharge': guestSurcharge,
        'effective_from': effectiveFrom,
        if (effectiveTo != null) 'effective_to': effectiveTo,
      },
      fromJson: (data) =>
          PricingRuleResponse.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<PricingRuleResponse> updatePricingRule(
    String id, {
    String? name,
    String? ratePerHour,
    bool? isPeak,
  }) async {
    final body = <String, dynamic>{};
    if (name != null) body['name'] = name;
    if (ratePerHour != null) body['rate_per_hour'] = ratePerHour;
    if (isPeak != null) body['is_peak'] = isPeak;

    return _client.request(
      ApiEndpoints.adminPricingRule(id),
      method: 'PUT',
      data: body,
      fromJson: (data) =>
          PricingRuleResponse.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<void> deactivatePricingRule(String id) async {
    await _client.request<dynamic>(
      ApiEndpoints.adminPricingRule(id),
      method: 'DELETE',
    );
  }

  Future<ApiSuccess<List<PricingHistoryResponse>>> listPricingHistory(
    String courtId, {
    int page = 1,
    int limit = 20,
  }) async {
    return _client.requestPaginated(
      ApiEndpoints.adminPricingHistory(courtId),
      queryParameters: {'page': page, 'limit': limit},
      fromJson: (data) => (data as List)
          .map((e) =>
              PricingHistoryResponse.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  // Blocked slots
  Future<BlockedSlotResponse> createBlockedSlot({
    required String courtId,
    required String blockType,
    String? date,
    String? startDate,
    String? endDate,
    List<int>? recurringDays,
    required String startTime,
    required String endTime,
    String? reason,
    bool notifyAffected = false,
  }) async {
    return _client.request(
      ApiEndpoints.adminBlockSlots,
      method: 'POST',
      data: {
        'court_id': courtId,
        'block_type': blockType,
        if (date != null) 'date': date,
        if (startDate != null) 'start_date': startDate,
        if (endDate != null) 'end_date': endDate,
        if (recurringDays != null) 'recurring_days': recurringDays,
        'start_time': startTime,
        'end_time': endTime,
        if (reason != null) 'reason': reason,
        'notify_affected': notifyAffected,
      },
      fromJson: (data) =>
          BlockedSlotResponse.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<ApiSuccess<List<BlockedSlotResponse>>> listBlockedSlots(
    String courtId, {
    int page = 1,
    int limit = 20,
  }) async {
    return _client.requestPaginated(
      ApiEndpoints.adminCourtBlockSlots(courtId),
      queryParameters: {'page': page, 'limit': limit},
      fromJson: (data) => (data as List)
          .map((e) =>
              BlockedSlotResponse.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Future<void> deleteBlockedSlot(String id) async {
    await _client.request<dynamic>(
      ApiEndpoints.adminBlockSlot(id),
      method: 'DELETE',
    );
  }
}
