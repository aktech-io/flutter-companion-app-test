class AuditLogResponse {
  final String id;
  final String adminUserId;
  final String adminName;
  final String action;
  final String entityType;
  final String? entityId;
  final Map<String, dynamic>? beforeState;
  final Map<String, dynamic>? afterState;
  final String description;
  final String? ipAddress;
  final String? userAgent;
  final String createdAt;

  const AuditLogResponse({
    required this.id,
    required this.adminUserId,
    required this.adminName,
    required this.action,
    required this.entityType,
    this.entityId,
    this.beforeState,
    this.afterState,
    required this.description,
    this.ipAddress,
    this.userAgent,
    required this.createdAt,
  });

  factory AuditLogResponse.fromJson(Map<String, dynamic> json) {
    return AuditLogResponse(
      id: json['id'] as String,
      adminUserId: json['admin_user_id'] as String,
      adminName: json['admin_name'] as String,
      action: json['action'] as String,
      entityType: json['entity_type'] as String,
      entityId: json['entity_id'] as String?,
      beforeState: json['before_state'] != null
          ? Map<String, dynamic>.from(json['before_state'] as Map)
          : null,
      afterState: json['after_state'] != null
          ? Map<String, dynamic>.from(json['after_state'] as Map)
          : null,
      description: json['description'] as String,
      ipAddress: json['ip_address'] as String?,
      userAgent: json['user_agent'] as String?,
      createdAt: json['created_at'] as String,
    );
  }
}
