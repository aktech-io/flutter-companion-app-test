import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_response.dart';
import '../../../core/network/dio_client.dart';
import '../domain/models/member_models.dart';

class MembersService {
  final _client = DioClient.instance;

  Future<ApiSuccess<List<AdminMemberResponse>>> listMembers({
    String? status,
    String? role,
    String? search,
    int page = 1,
    int limit = 20,
  }) async {
    final params = <String, dynamic>{'page': page, 'page_size': limit};
    if (status != null) params['status'] = status;
    if (role != null) params['role'] = role;
    if (search != null && search.isNotEmpty) params['search'] = search;

    return _client.requestPaginated(
      ApiEndpoints.adminMembers,
      queryParameters: params,
      fromJson: (data) => (data as List)
          .map((e) =>
              AdminMemberResponse.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Future<AdminMemberResponse> getMember(String id) async {
    return _client.request(
      ApiEndpoints.adminMember(id),
      fromJson: (data) =>
          AdminMemberResponse.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<AdminMemberResponse> approveMember(String id) async {
    return _client.request(
      ApiEndpoints.adminMemberApprove(id),
      method: 'PUT',
      fromJson: (data) =>
          AdminMemberResponse.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<AdminMemberResponse> suspendMember(
      String id, String reason) async {
    return _client.request(
      ApiEndpoints.adminMemberSuspend(id),
      method: 'PUT',
      data: {'reason': reason},
      fromJson: (data) =>
          AdminMemberResponse.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<AdminMemberResponse> blacklistMember(
      String id, String reason) async {
    return _client.request(
      ApiEndpoints.adminMemberBlacklist(id),
      method: 'POST',
      data: {'reason': reason},
      fromJson: (data) =>
          AdminMemberResponse.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<AdminMemberResponse> updateRole(
      String id, String role) async {
    return _client.request(
      ApiEndpoints.adminMemberRole(id),
      method: 'PUT',
      data: {'role': role},
      fromJson: (data) =>
          AdminMemberResponse.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<void> resetMemberPassword(String id) async {
    await _client.request<dynamic>(
      ApiEndpoints.adminMemberResetPassword(id),
      method: 'POST',
    );
  }

  Future<String> exportMembers() async {
    return _client.request(
      ApiEndpoints.adminMembersExport,
      fromJson: (data) => data as String,
    );
  }
}
