import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_response.dart';
import '../../../core/network/dio_client.dart';
import '../domain/models/audit_log_models.dart';

class AuditLogsService {
  final _client = DioClient.instance;

  Future<ApiSuccess<List<AuditLogResponse>>> listAuditLogs({
    String? search,
    String? action,
    String? entityType,
    String? dateFrom,
    String? dateTo,
    int page = 1,
    int limit = 20,
  }) async {
    final params = <String, dynamic>{'page': page, 'limit': limit};
    if (search != null && search.isNotEmpty) params['search'] = search;
    if (action != null) params['action'] = action;
    if (entityType != null) params['entity_type'] = entityType;
    if (dateFrom != null) params['date_from'] = dateFrom;
    if (dateTo != null) params['date_to'] = dateTo;

    return _client.requestPaginated(
      ApiEndpoints.adminAuditLogs,
      queryParameters: params,
      fromJson: (data) => (data as List)
          .map((e) =>
              AuditLogResponse.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Future<AuditLogResponse> getAuditLog(String id) async {
    return _client.request(
      ApiEndpoints.adminAuditLog(id),
      fromJson: (data) =>
          AuditLogResponse.fromJson(data as Map<String, dynamic>),
    );
  }
}
