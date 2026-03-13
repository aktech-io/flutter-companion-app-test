import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/dio_client.dart';
import '../domain/models/settings_models.dart';

class SettingsService {
  final _client = DioClient.instance;

  Future<List<SettingResponse>> listSettings() async {
    return _client.request(
      ApiEndpoints.adminSettings,
      fromJson: (data) => (data as List)
          .map((e) => SettingResponse.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Future<SettingResponse> getSetting(String key) async {
    return _client.request(
      ApiEndpoints.adminSetting(key),
      fromJson: (data) =>
          SettingResponse.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<SettingResponse> updateSetting(
    String key,
    dynamic value, {
    String? description,
  }) async {
    final body = <String, dynamic>{'value': value};
    if (description != null) {
      body['description'] = description;
    }
    return _client.request(
      ApiEndpoints.adminSetting(key),
      method: 'PUT',
      data: body,
      fromJson: (data) =>
          SettingResponse.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<void> bulkUpdate(List<Map<String, dynamic>> settings) async {
    await _client.request<dynamic>(
      ApiEndpoints.adminSettingsBulk,
      method: 'PUT',
      data: {'settings': settings},
    );
  }
}
