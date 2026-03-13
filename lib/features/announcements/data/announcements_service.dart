import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_response.dart';
import '../../../core/network/dio_client.dart';
import '../domain/models/announcement_models.dart';

class AnnouncementsService {
  final _client = DioClient.instance;

  /// List public announcements (for members)
  Future<ApiSuccess<List<AnnouncementResponse>>> listPublic({
    int page = 1,
    int limit = 20,
  }) async {
    return _client.requestPaginated(
      ApiEndpoints.announcements,
      queryParameters: {'page': page, 'page_size': limit},
      fromJson: (data) => (data as List)
          .map((e) =>
              AnnouncementResponse.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  /// List admin announcements (all statuses)
  Future<ApiSuccess<List<AnnouncementResponse>>> listAdmin({
    int page = 1,
    int limit = 20,
  }) async {
    return _client.requestPaginated(
      ApiEndpoints.adminAnnouncements,
      queryParameters: {'page': page, 'page_size': limit},
      fromJson: (data) => (data as List)
          .map((e) =>
              AnnouncementResponse.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  /// Get single announcement (public)
  Future<AnnouncementResponse> getAnnouncement(String id) async {
    return _client.request(
      ApiEndpoints.announcement(id),
      fromJson: (data) =>
          AnnouncementResponse.fromJson(data as Map<String, dynamic>),
    );
  }

  /// Create announcement (admin)
  Future<AnnouncementResponse> createAnnouncement({
    required String title,
    required String body,
    required List<String> types,
    required String targetAudience,
    List<String>? targetUserIds,
    String? scheduledAt,
    String? imageUrl,
    String? ctaLabel,
    String? ctaUrl,
    String? expiresAt,
  }) async {
    final data = <String, dynamic>{
      'title': title,
      'body': body,
      'types': types,
      'target_audience': targetAudience,
    };
    if (targetUserIds != null) data['target_user_ids'] = targetUserIds;
    if (scheduledAt != null) data['scheduled_at'] = scheduledAt;
    if (imageUrl != null) data['image_url'] = imageUrl;
    if (ctaLabel != null) data['cta_label'] = ctaLabel;
    if (ctaUrl != null) data['cta_url'] = ctaUrl;
    if (expiresAt != null) data['expires_at'] = expiresAt;

    return _client.request(
      ApiEndpoints.adminAnnouncements,
      method: 'POST',
      data: data,
      fromJson: (d) =>
          AnnouncementResponse.fromJson(d as Map<String, dynamic>),
    );
  }

  /// Update announcement (admin)
  Future<AnnouncementResponse> updateAnnouncement(
    String id, {
    required String title,
    required String body,
    required List<String> types,
    required String targetAudience,
    List<String>? targetUserIds,
    String? scheduledAt,
    String? imageUrl,
    String? ctaLabel,
    String? ctaUrl,
    String? expiresAt,
  }) async {
    final data = <String, dynamic>{
      'title': title,
      'body': body,
      'types': types,
      'target_audience': targetAudience,
    };
    if (targetUserIds != null) data['target_user_ids'] = targetUserIds;
    if (scheduledAt != null) data['scheduled_at'] = scheduledAt;
    if (imageUrl != null) data['image_url'] = imageUrl;
    if (ctaLabel != null) data['cta_label'] = ctaLabel;
    if (ctaUrl != null) data['cta_url'] = ctaUrl;
    if (expiresAt != null) data['expires_at'] = expiresAt;

    return _client.request(
      ApiEndpoints.adminAnnouncement(id),
      method: 'PUT',
      data: data,
      fromJson: (d) =>
          AnnouncementResponse.fromJson(d as Map<String, dynamic>),
    );
  }

  /// Delete announcement (admin)
  Future<void> deleteAnnouncement(String id) async {
    await _client.request<dynamic>(
      ApiEndpoints.adminAnnouncement(id),
      method: 'DELETE',
    );
  }

  /// Send announcement (admin)
  Future<void> sendAnnouncement(String id) async {
    await _client.request<dynamic>(
      ApiEndpoints.adminAnnouncementSend(id),
      method: 'POST',
    );
  }
}
