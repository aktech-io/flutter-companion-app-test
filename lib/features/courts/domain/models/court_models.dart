enum CourtStatus { active, inactive, maintenance }

CourtStatus courtStatusFromString(String s) {
  switch (s) {
    case 'ACTIVE':
      return CourtStatus.active;
    case 'INACTIVE':
      return CourtStatus.inactive;
    case 'MAINTENANCE':
      return CourtStatus.maintenance;
    default:
      return CourtStatus.active;
  }
}

String courtStatusToString(CourtStatus s) {
  switch (s) {
    case CourtStatus.active:
      return 'ACTIVE';
    case CourtStatus.inactive:
      return 'INACTIVE';
    case CourtStatus.maintenance:
      return 'MAINTENANCE';
  }
}

class DayHours {
  final String start;
  final String end;

  const DayHours({required this.start, required this.end});

  factory DayHours.fromJson(Map<String, dynamic> json) {
    return DayHours(
      start: json['start'] as String,
      end: json['end'] as String,
    );
  }
}

class OperatingHours {
  final DayHours? monday;
  final DayHours? tuesday;
  final DayHours? wednesday;
  final DayHours? thursday;
  final DayHours? friday;
  final DayHours? saturday;
  final DayHours? sunday;

  const OperatingHours({
    this.monday,
    this.tuesday,
    this.wednesday,
    this.thursday,
    this.friday,
    this.saturday,
    this.sunday,
  });

  factory OperatingHours.fromJson(Map<String, dynamic> json) {
    return OperatingHours(
      monday: json['monday'] != null
          ? DayHours.fromJson(json['monday'] as Map<String, dynamic>)
          : null,
      tuesday: json['tuesday'] != null
          ? DayHours.fromJson(json['tuesday'] as Map<String, dynamic>)
          : null,
      wednesday: json['wednesday'] != null
          ? DayHours.fromJson(json['wednesday'] as Map<String, dynamic>)
          : null,
      thursday: json['thursday'] != null
          ? DayHours.fromJson(json['thursday'] as Map<String, dynamic>)
          : null,
      friday: json['friday'] != null
          ? DayHours.fromJson(json['friday'] as Map<String, dynamic>)
          : null,
      saturday: json['saturday'] != null
          ? DayHours.fromJson(json['saturday'] as Map<String, dynamic>)
          : null,
      sunday: json['sunday'] != null
          ? DayHours.fromJson(json['sunday'] as Map<String, dynamic>)
          : null,
    );
  }

  String get summary {
    final days = <String, DayHours?>{
      'Mon': monday,
      'Tue': tuesday,
      'Wed': wednesday,
      'Thu': thursday,
      'Fri': friday,
      'Sat': saturday,
      'Sun': sunday,
    };
    final activeDays = days.entries.where((e) => e.value != null).toList();
    if (activeDays.isEmpty) return 'Closed';
    final first = activeDays.first.value!;
    return '${first.start} - ${first.end} (${activeDays.length} days)';
  }
}

class CourtResponse {
  final String id;
  final String name;
  final String displayName;
  final String? description;
  final List<String> photoUrls;
  final CourtStatus status;
  final OperatingHours operatingHours;
  final String createdAt;
  final String updatedAt;

  const CourtResponse({
    required this.id,
    required this.name,
    required this.displayName,
    this.description,
    required this.photoUrls,
    required this.status,
    required this.operatingHours,
    required this.createdAt,
    required this.updatedAt,
  });

  factory CourtResponse.fromJson(Map<String, dynamic> json) {
    return CourtResponse(
      id: json['id'] as String,
      name: json['name'] as String,
      displayName: json['display_name'] as String,
      description: json['description'] as String?,
      photoUrls: (json['photo_urls'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      status: courtStatusFromString(json['status'] as String),
      operatingHours: OperatingHours.fromJson(
          json['operating_hours'] as Map<String, dynamic>),
      createdAt: json['created_at'] as String,
      updatedAt: json['updated_at'] as String,
    );
  }
}
