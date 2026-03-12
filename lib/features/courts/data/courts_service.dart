import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/dio_client.dart';
import '../domain/models/court_models.dart';

class CourtsService {
  final _client = DioClient.instance;

  Future<List<CourtResponse>> listCourts({CourtStatus? status}) async {
    return _client.request(
      ApiEndpoints.courts,
      auth: false,
      queryParameters: status != null
          ? {'status': courtStatusToString(status)}
          : null,
      fromJson: (data) => (data as List)
          .map((e) => CourtResponse.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Future<CourtResponse> getCourt(String id) async {
    return _client.request(
      ApiEndpoints.court(id),
      auth: false,
      fromJson: (data) =>
          CourtResponse.fromJson(data as Map<String, dynamic>),
    );
  }
}
