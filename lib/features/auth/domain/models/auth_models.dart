enum MemberTier { pilot, nonPilotMember, walkingCustomer, coach }

MemberTier memberTierFromString(String s) {
  switch (s) {
    case 'PILOT':
      return MemberTier.pilot;
    case 'NON_PILOT_MEMBER':
      return MemberTier.nonPilotMember;
    case 'WALKING_CUSTOMER':
      return MemberTier.walkingCustomer;
    case 'COACH':
      return MemberTier.coach;
    default:
      return MemberTier.walkingCustomer;
  }
}

String memberTierToString(MemberTier tier) {
  switch (tier) {
    case MemberTier.pilot:
      return 'PILOT';
    case MemberTier.nonPilotMember:
      return 'NON_PILOT_MEMBER';
    case MemberTier.walkingCustomer:
      return 'WALKING_CUSTOMER';
    case MemberTier.coach:
      return 'COACH';
  }
}

enum UserRole { member, courtAdmin, financeOfficer, superAdmin }

UserRole userRoleFromString(String s) {
  switch (s) {
    case 'MEMBER':
      return UserRole.member;
    case 'COURT_ADMIN':
      return UserRole.courtAdmin;
    case 'FINANCE_OFFICER':
      return UserRole.financeOfficer;
    case 'SUPER_ADMIN':
      return UserRole.superAdmin;
    default:
      return UserRole.member;
  }
}

String userRoleToString(UserRole role) {
  switch (role) {
    case UserRole.member:
      return 'MEMBER';
    case UserRole.courtAdmin:
      return 'COURT_ADMIN';
    case UserRole.financeOfficer:
      return 'FINANCE_OFFICER';
    case UserRole.superAdmin:
      return 'SUPER_ADMIN';
  }
}

enum UserStatus { active, pending, suspended }

UserStatus userStatusFromString(String s) {
  switch (s) {
    case 'ACTIVE':
      return UserStatus.active;
    case 'PENDING':
      return UserStatus.pending;
    case 'SUSPENDED':
      return UserStatus.suspended;
    default:
      return UserStatus.pending;
  }
}

class UserResponse {
  final String id;
  final String? eaEmployeeId;
  final String fullName;
  final String email;
  final bool emailVerified;
  final String phone;
  final bool phoneVerified;
  final UserRole role;
  final UserStatus status;
  final String? profilePhotoUrl;
  final String? telebirrPhone;
  final bool totpEnabled;
  final MemberTier? memberTier;
  final String createdAt;

  const UserResponse({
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
    required this.createdAt,
  });

  factory UserResponse.fromJson(Map<String, dynamic> json) {
    return UserResponse(
      id: json['id'] as String,
      eaEmployeeId: json['ea_employee_id'] as String?,
      fullName: json['full_name'] as String,
      email: json['email'] as String,
      emailVerified: json['email_verified'] as bool,
      phone: json['phone'] as String,
      phoneVerified: json['phone_verified'] as bool,
      role: userRoleFromString(json['role'] as String),
      status: userStatusFromString(json['status'] as String),
      profilePhotoUrl: json['profile_photo_url'] as String?,
      telebirrPhone: json['telebirr_phone'] as String?,
      totpEnabled: json['totp_enabled'] as bool,
      memberTier: json['member_tier'] != null
          ? memberTierFromString(json['member_tier'] as String)
          : null,
      createdAt: json['created_at'] as String,
    );
  }
}

class AuthResponse {
  final String accessToken;
  final String refreshToken;
  final int expiresIn;
  final UserResponse user;

  const AuthResponse({
    required this.accessToken,
    required this.refreshToken,
    required this.expiresIn,
    required this.user,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      accessToken: json['access_token'] as String,
      refreshToken: json['refresh_token'] as String,
      expiresIn: json['expires_in'] as int,
      user: UserResponse.fromJson(json['user'] as Map<String, dynamic>),
    );
  }
}

class TOTPPendingResponse {
  final String tempToken;

  const TOTPPendingResponse({required this.tempToken});

  factory TOTPPendingResponse.fromJson(Map<String, dynamic> json) {
    return TOTPPendingResponse(tempToken: json['temp_token'] as String);
  }
}

/// Login result can be either AuthResponse (success) or TOTPPendingResponse (needs 2FA)
class LoginResult {
  final AuthResponse? authResponse;
  final TOTPPendingResponse? totpPending;

  const LoginResult({this.authResponse, this.totpPending});

  bool get requiresTotp => totpPending != null;

  factory LoginResult.fromJson(Map<String, dynamic> json) {
    if (json['requires_totp'] == true) {
      return LoginResult(totpPending: TOTPPendingResponse.fromJson(json));
    }
    return LoginResult(authResponse: AuthResponse.fromJson(json));
  }
}
