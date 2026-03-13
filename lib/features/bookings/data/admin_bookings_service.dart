import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_response.dart';
import '../../../core/network/dio_client.dart';
import '../domain/models/booking_models.dart';

class AdminBookingsService {
  final _client = DioClient.instance;

  Future<ApiSuccess<List<BookingResponse>>> listBookings({
    String? status,
    String? courtId,
    String? date,
    String? search,
    int page = 1,
    int limit = 20,
  }) async {
    final params = <String, dynamic>{'page': page, 'limit': limit};
    if (status != null) params['status'] = status;
    if (courtId != null) params['court_id'] = courtId;
    if (date != null) params['date'] = date;
    if (search != null && search.isNotEmpty) params['search'] = search;

    return _client.requestPaginated(
      ApiEndpoints.adminBookings,
      queryParameters: params,
      fromJson: (data) => (data as List)
          .map((e) => BookingResponse.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Future<BookingDetailResponse> getBooking(String id) async {
    return _client.request(
      ApiEndpoints.adminBooking(id),
      fromJson: (data) =>
          BookingDetailResponse.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<BookingDetailResponse> updateNotes(
      String id, String notes) async {
    return _client.request(
      ApiEndpoints.adminBookingNotes(id),
      method: 'PUT',
      data: {'admin_notes': notes},
      fromJson: (data) =>
          BookingDetailResponse.fromJson(data as Map<String, dynamic>),
    );
  }
}
