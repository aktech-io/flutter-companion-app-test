import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/dio_client.dart';
import '../domain/models/coach_models.dart';

class CoachesService {
  final _client = DioClient.instance;

  Future<List<Coach>> listCoaches() async {
    return _client.request(
      ApiEndpoints.coaches,
      fromJson: (data) => (data as List)
          .map((e) => Coach.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Future<Coach> getCoach(String id) async {
    return _client.request(
      ApiEndpoints.coach(id),
      fromJson: (data) => Coach.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<List<CoachAvailability>> getCoachSchedule(String id) async {
    return _client.request(
      ApiEndpoints.coachSchedule(id),
      fromJson: (data) => (data as List)
          .map((e) => CoachAvailability.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Future<List<CoachSession>> getPendingSessions() async {
    return _client.request(
      ApiEndpoints.coachSessionsPending,
      fromJson: (data) => (data as List)
          .map((e) => CoachSession.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Future<void> acceptSession(String bookingId) async {
    await _client.request(
      ApiEndpoints.coachSessionAccept(bookingId),
      method: 'POST',
      fromJson: (_) => null,
    );
  }

  Future<void> declineSession(String bookingId) async {
    await _client.request(
      ApiEndpoints.coachSessionDecline(bookingId),
      method: 'POST',
      fromJson: (_) => null,
    );
  }
}
