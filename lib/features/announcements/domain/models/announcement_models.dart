class AnnouncementResponse {
  final String id;
  final String title;
  final String body;
  final List<String> types;
  final String status;
  final String targetAudience;
  final int? recipientCount;
  final String? scheduledAt;
  final String? sentAt;
  final String? imageUrl;
  final String? ctaLabel;
  final String? ctaUrl;
  final String? expiresAt;
  final String? createdByName;
  final String createdAt;
  final String updatedAt;

  const AnnouncementResponse({
    required this.id,
    required this.title,
    required this.body,
    required this.types,
    required this.status,
    required this.targetAudience,
    this.recipientCount,
    this.scheduledAt,
    this.sentAt,
    this.imageUrl,
    this.ctaLabel,
    this.ctaUrl,
    this.expiresAt,
    this.createdByName,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isSent => status == 'SENT';
  bool get isDraft => status == 'DRAFT';
  bool get isScheduled => status == 'SCHEDULED';

  /// Primary display type (first in list)
  String get primaryType => types.isNotEmpty ? types.first : 'INFO';

  factory AnnouncementResponse.fromJson(Map<String, dynamic> json) {
    return AnnouncementResponse(
      id: json['id'] as String,
      title: json['title'] as String,
      body: json['body'] as String,
      types: (json['types'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      status: json['status'] as String,
      targetAudience: json['target_audience'] as String,
      recipientCount: json['recipient_count'] as int?,
      scheduledAt: json['scheduled_at'] as String?,
      sentAt: json['sent_at'] as String?,
      imageUrl: json['image_url'] as String?,
      ctaLabel: json['cta_label'] as String?,
      ctaUrl: json['cta_url'] as String?,
      expiresAt: json['expires_at'] as String?,
      createdByName: json['created_by_name'] as String?,
      createdAt: json['created_at'] as String,
      updatedAt: json['updated_at'] as String,
    );
  }
}
