import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_response.dart';
import '../../../core/network/dio_client.dart';
import '../domain/models/booking_models.dart';

class BookingsService {
  final _client = DioClient.instance;

  Future<CreateBookingResult> createBooking({
    required String courtId,
    required String date,
    required String startTime,
    required int durationHours,
    List<String>? guestNames,
    List<Map<String, dynamic>>? players,
    String? coachId,
    bool? isCoachingSession,
    String? telebirrPhone,
    bool useCredits = false,
  }) async {
    return _client.request(
      ApiEndpoints.bookings,
      method: 'POST',
      data: {
        'court_id': courtId,
        'date': date,
        'start_time': startTime,
        'duration_hours': durationHours,
        if (guestNames != null && guestNames.isNotEmpty)
          'guest_names': guestNames,
        if (players != null && players.isNotEmpty) 'players': players,
        if (coachId != null) 'coach_id': coachId,
        if (isCoachingSession == true) 'is_coaching_session': true,
        if (useCredits) 'use_credits': true,
        if (!useCredits && telebirrPhone != null && telebirrPhone.isNotEmpty)
          'telebirr_phone': telebirrPhone,
      },
      fromJson: (data) =>
          CreateBookingResult.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<ApiSuccess<List<BookingResponse>>> listMyBookings({
    String? status,
    String? date,
    int page = 1,
    int limit = 20,
  }) async {
    final params = <String, dynamic>{'page': page, 'limit': limit};
    if (status != null) params['status'] = status;
    if (date != null) params['date'] = date;

    return _client.requestPaginated(
      ApiEndpoints.bookings,
      queryParameters: params,
      fromJson: (data) => (data as List)
          .map((e) => BookingResponse.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Future<BookingDetailResponse> getBooking(String id) async {
    return _client.request(
      ApiEndpoints.booking(id),
      fromJson: (data) =>
          BookingDetailResponse.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<BookingResponse> cancelBooking(String id) async {
    return _client.request(
      ApiEndpoints.bookingCancel(id),
      method: 'POST',
      fromJson: (data) =>
          BookingResponse.fromJson(data as Map<String, dynamic>),
    );
  }
}
