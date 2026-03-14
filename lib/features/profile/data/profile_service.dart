import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/dio_client.dart';

class ProfileResponse {
  final String id;
  final String? eaEmployeeId;
  final String fullName;
  final String email;
  final bool emailVerified;
  final String phone;
  final bool phoneVerified;
  final String role;
  final String status;
  final String? profilePhotoUrl;
  final String? telebirrPhone;
  final bool totpEnabled;
  final String? memberTier;
  final String? lastLoginAt;
  final String createdAt;
  final String updatedAt;

  const ProfileResponse({
    required this.id,
    this.eaEmployeeId,
    required this.fullName,
    required this.email,
    required this.emailVerified,
    required this.phone,
    required this.phoneVerified,
    required this.role,
    required this.status,
    this.profilePhotoUrl,
    this.telebirrPhone,
    required this.totpEnabled,
    this.memberTier,
    this.lastLoginAt,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ProfileResponse.fromJson(Map<String, dynamic> json) {
    return ProfileResponse(
      id: json['id'] as String,
      eaEmployeeId: json['ea_employee_id'] as String?,
      fullName: json['full_name'] as String,
      email: json['email'] as String,
      emailVerified: json['email_verified'] as bool,
      phone: json['phone'] as String,
      phoneVerified: json['phone_verified'] as bool,
      role: json['role'] as String,
      status: json['status'] as String,
      profilePhotoUrl: json['profile_photo_url'] as String?,
      telebirrPhone: json['telebirr_phone'] as String?,
      totpEnabled: json['totp_enabled'] as bool,
      memberTier: json['member_tier'] as String?,
      lastLoginAt: json['last_login_at'] as String?,
      createdAt: json['created_at'] as String,
      updatedAt: json['updated_at'] as String,
    );
  }
}

class UserStatsResponse {
  final int totalBookings;
  final int cancelledBookings;
  final int noShowCount;
  final String totalSpent;

  const UserStatsResponse({
    required this.totalBookings,
    required this.cancelledBookings,
    required this.noShowCount,
    required this.totalSpent,
  });

  factory UserStatsResponse.fromJson(Map<String, dynamic> json) {
    return UserStatsResponse(
      totalBookings: json['total_bookings'] as int,
      cancelledBookings: json['cancelled_bookings'] as int,
      noShowCount: json['no_show_count'] as int,
      totalSpent: json['total_spent'] as String,
    );
  }
}

class ProfileService {
  final _client = DioClient.instance;

  Future<ProfileResponse> getProfile() async {
    return _client.request(
      ApiEndpoints.profile,
      fromJson: (data) =>
          ProfileResponse.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<ProfileResponse> updateProfile({
    String? fullName,
    String? email,
    String? phone,
    String? telebirrPhone,
  }) async {
    final body = <String, dynamic>{};
    if (fullName != null) body['full_name'] = fullName;
    if (email != null) body['email'] = email;
    if (phone != null) body['phone'] = phone;
    if (telebirrPhone != null) body['telebirr_phone'] = telebirrPhone;

    return _client.request(
      ApiEndpoints.profile,
      method: 'PUT',
      data: body,
      fromJson: (data) =>
          ProfileResponse.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    await _client.request<dynamic>(
      ApiEndpoints.password,
      method: 'PUT',
      data: {
        'current_password': currentPassword,
        'new_password': newPassword,
        'confirm_password': confirmPassword,
      },
    );
  }

  Future<UserStatsResponse> getUserStats() async {
    return _client.request(
      ApiEndpoints.userStats,
      fromJson: (data) =>
          UserStatsResponse.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<void> deleteAccount() async {
    await _client.request(
      ApiEndpoints.profileUpdate,
      method: 'DELETE',
      fromJson: (_) => null,
    );
  }
}
