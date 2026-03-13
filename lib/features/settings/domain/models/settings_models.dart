class SettingResponse {
  final String key;
  final dynamic value;
  final String? description;
  final String updatedAt;
  final String? updatedBy;

  const SettingResponse({
    required this.key,
    required this.value,
    this.description,
    required this.updatedAt,
    this.updatedBy,
  });

  factory SettingResponse.fromJson(Map<String, dynamic> json) {
    return SettingResponse(
      key: json['key'] as String,
      value: json['value'],
      description: json['description'] as String?,
      updatedAt: json['updated_at'] as String,
      updatedBy: json['updated_by'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'key': key,
        'value': value,
        'description': description,
        'updated_at': updatedAt,
        'updated_by': updatedBy,
      };
}
