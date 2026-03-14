class Coach {
  final String id;
  final String userId;
  final String fullName;
  final String? bio;
  final List<String> specialties;
  final String? coachingFeePerHour;
  final bool availableForBooking;
  final String? profilePhotoUrl;
  final String createdAt;

  const Coach({
    required this.id,
    required this.userId,
    required this.fullName,
    this.bio,
    required this.specialties,
    this.coachingFeePerHour,
    required this.availableForBooking,
    this.profilePhotoUrl,
    required this.createdAt,
  });

  factory Coach.fromJson(Map<String, dynamic> json) {
    return Coach(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      fullName: json['full_name'] as String,
      bio: json['bio'] as String?,
      specialties: (json['specialties'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      coachingFeePerHour: json['coaching_fee_per_hour'] as String?,
      availableForBooking: json['available_for_booking'] as bool? ?? true,
      profilePhotoUrl: json['profile_photo_url'] as String?,
      createdAt: json['created_at'] as String,
    );
  }
}

class CoachAvailability {
  final String id;
  final int dayOfWeek;
  final String startTime;
  final String endTime;

  const CoachAvailability({
    required this.id,
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
  });

  factory CoachAvailability.fromJson(Map<String, dynamic> json) {
    return CoachAvailability(
      id: json['id'] as String,
      dayOfWeek: json['day_of_week'] as int,
      startTime: json['start_time'] as String,
      endTime: json['end_time'] as String,
    );
  }
}

class CoachSession {
  final String bookingId;
  final String? bookingRef;
  final String? bookerName;
  final String? courtName;
  final String date;
  final String startTime;
  final String endTime;
  final int durationHours;
  final String status;

  const CoachSession({
    required this.bookingId,
    this.bookingRef,
    this.bookerName,
    this.courtName,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.durationHours,
    required this.status,
  });

  factory CoachSession.fromJson(Map<String, dynamic> json) {
    return CoachSession(
      bookingId: json['booking_id'] as String,
      bookingRef: json['booking_ref'] as String?,
      bookerName: json['booker_name'] as String?,
      courtName: json['court_name'] as String?,
      date: json['date'] as String,
      startTime: json['start_time'] as String,
      endTime: json['end_time'] as String,
      durationHours: json['duration_hours'] as int,
      status: json['status'] as String,
    );
  }
}
