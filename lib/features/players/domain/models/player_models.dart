import '../../../auth/domain/models/auth_models.dart';

class SavedPlayer {
  final String id;
  final String displayName;
  final String? phone;
  final String? relationship;
  final String? linkedUserId;
  final int timesPlayed;
  final String createdAt;

  const SavedPlayer({
    required this.id,
    required this.displayName,
    this.phone,
    this.relationship,
    this.linkedUserId,
    required this.timesPlayed,
    required this.createdAt,
  });

  factory SavedPlayer.fromJson(Map<String, dynamic> json) {
    return SavedPlayer(
      id: json['id'] as String,
      displayName: json['display_name'] as String,
      phone: json['phone'] as String?,
      relationship: json['relationship'] as String?,
      linkedUserId: json['linked_user_id'] as String?,
      timesPlayed: json['times_played'] as int? ?? 0,
      createdAt: json['created_at'] as String,
    );
  }
}

class PlayerLookupResult {
  final String userId;
  final String fullName;
  final String? phone;
  final MemberTier? memberTier;
  final String? profilePhotoUrl;

  const PlayerLookupResult({
    required this.userId,
    required this.fullName,
    this.phone,
    this.memberTier,
    this.profilePhotoUrl,
  });

  factory PlayerLookupResult.fromJson(Map<String, dynamic> json) {
    return PlayerLookupResult(
      userId: json['user_id'] as String,
      fullName: json['full_name'] as String,
      phone: json['phone'] as String?,
      memberTier: json['member_tier'] != null
          ? memberTierFromString(json['member_tier'] as String)
          : null,
      profilePhotoUrl: json['profile_photo_url'] as String?,
    );
  }
}

class BookingPlayer {
  final String id;
  final String displayName;
  final MemberTier? memberTier;
  final String? amountCharged;
  final bool isBooker;
  final bool checkedIn;
  final String? profilePhotoUrl;

  const BookingPlayer({
    required this.id,
    required this.displayName,
    this.memberTier,
    this.amountCharged,
    required this.isBooker,
    required this.checkedIn,
    this.profilePhotoUrl,
  });

  factory BookingPlayer.fromJson(Map<String, dynamic> json) {
    return BookingPlayer(
      id: json['id'] as String,
      displayName: json['display_name'] as String,
      memberTier: json['member_tier'] != null
          ? memberTierFromString(json['member_tier'] as String)
          : null,
      amountCharged: json['amount_charged'] as String?,
      isBooker: json['is_booker'] as bool? ?? false,
      checkedIn: json['checked_in'] as bool? ?? false,
      profilePhotoUrl: json['profile_photo_url'] as String?,
    );
  }
}
