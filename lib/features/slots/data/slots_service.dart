import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/dio_client.dart';
import '../domain/models/slot_models.dart';

class SlotsService {
  final _client = DioClient.instance;

  Future<AvailabilityGrid> getAvailability({
    required String date,
    String? courtId,
  }) async {
    final params = <String, dynamic>{'date': date};
    if (courtId != null) params['court_id'] = courtId;

    return _client.request(
      ApiEndpoints.slotsAvailability,
      queryParameters: params,
      fromJson: (data) =>
          AvailabilityGrid.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<LockSlotResponse> lockSlot({
    required String courtId,
    required String date,
    required String startTime,
  }) async {
    return _client.request(
      ApiEndpoints.slotsLock,
      method: 'POST',
      data: {
        'court_id': courtId,
        'date': date,
        'start_time': startTime,
      },
      fromJson: (data) =>
          LockSlotResponse.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<void> releaseSlot({
    required String courtId,
    required String date,
    required String startTime,
  }) async {
    await _client.request<dynamic>(
      ApiEndpoints.slotsLock,
      method: 'DELETE',
      data: {
        'court_id': courtId,
        'date': date,
        'start_time': startTime,
      },
    );
  }
}
