import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_response.dart';
import '../../../core/network/dio_client.dart';
import '../domain/models/notification_models.dart';

class NotificationsService {
  final _client = DioClient.instance;

  Future<ApiSuccess<List<NotificationResponse>>> listNotifications({
    int page = 1,
    int pageSize = 20,
  }) async {
    return _client.requestPaginated(
      ApiEndpoints.notifications,
      queryParameters: {'page': page, 'page_size': pageSize},
      fromJson: (data) => (data as List)
          .map((e) =>
              NotificationResponse.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Future<int> getUnreadCount() async {
    return _client.request(
      ApiEndpoints.notificationsUnreadCount,
      fromJson: (data) {
        if (data is int) return data;
        if (data is Map<String, dynamic>) {
          return (data['count'] ?? data['unread_count'] ?? 0) as int;
        }
        return 0;
      },
    );
  }

  Future<void> markRead(String id) async {
    await _client.request<dynamic>(
      ApiEndpoints.notificationRead(id),
      method: 'PUT',
    );
  }

  Future<void> markAllRead() async {
    await _client.request<dynamic>(
      ApiEndpoints.notificationsReadAll,
      method: 'PUT',
    );
  }

  Future<NotificationPreferences> getPreferences() async {
    return _client.request(
      ApiEndpoints.notificationPreferences,
      fromJson: (data) =>
          NotificationPreferences.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<NotificationPreferences> updatePreferences(
      NotificationPreferences prefs) async {
    return _client.request(
      ApiEndpoints.notificationPreferences,
      method: 'PUT',
      data: prefs.toJson(),
      fromJson: (data) =>
          NotificationPreferences.fromJson(data as Map<String, dynamic>),
    );
  }
}
