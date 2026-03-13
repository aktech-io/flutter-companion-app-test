/// Matches backend admin.UserResponse (list) + admin.UserDetailResponse (detail).
/// Fields only present in the detail response are nullable.
class AdminMemberResponse {
  final String id;
  final String? eaEmployeeId;
  final String fullName;
  final String email;
  final String phone;
  final String role;
  final String status;
  final String? profilePhotoUrl;
  final String? lastLoginAt;
  final String createdAt;

  // Detail-only fields (from UserDetailResponse, not in list response)
  final bool? emailVerified;
  final bool? phoneVerified;
  final String? telebirrPhone;
  final String? approvedAt;
  final String? suspendedAt;
  final String? suspendedReason;
  final int? totalBookings;
  final int? cancelledBookings;
  final int? noShowCount;
  final String? totalSpent;

  const AdminMemberResponse({
    required this.id,
    this.eaEmployeeId,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.role,
    required this.status,
    this.profilePhotoUrl,
    this.lastLoginAt,
    required this.createdAt,
    this.emailVerified,
    this.phoneVerified,
    this.telebirrPhone,
    this.approvedAt,
    this.suspendedAt,
    this.suspendedReason,
    this.totalBookings,
    this.cancelledBookings,
    this.noShowCount,
    this.totalSpent,
  });

  factory AdminMemberResponse.fromJson(Map<String, dynamic> json) {
    return AdminMemberResponse(
      id: json['id'] as String,
      eaEmployeeId: json['ea_employee_id'] as String?,
      fullName: json['full_name'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String,
      role: json['role'] as String,
      status: json['status'] as String,
      profilePhotoUrl: json['profile_photo_url'] as String?,
      lastLoginAt: json['last_login_at'] as String?,
      createdAt: json['created_at'] as String,
      emailVerified: json['email_verified'] as bool?,
      phoneVerified: json['phone_verified'] as bool?,
      telebirrPhone: json['telebirr_phone'] as String?,
      approvedAt: json['approved_at'] as String?,
      suspendedAt: json['suspended_at'] as String?,
      suspendedReason: json['suspended_reason'] as String?,
      totalBookings: json['total_bookings'] as int?,
      cancelledBookings: json['cancelled_bookings'] as int?,
      noShowCount: json['no_show_count'] as int?,
      totalSpent: json['total_spent'] as String?,
    );
  }
}
