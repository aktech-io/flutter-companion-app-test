import 'package:flutter_test/flutter_test.dart';
import 'package:alpa_tennis/features/auth/domain/models/auth_models.dart';

void main() {
  group('MemberTier enum', () {
    test('fromString parses all valid tiers', () {
      expect(memberTierFromString('PILOT'), MemberTier.pilot);
      expect(memberTierFromString('NON_PILOT_MEMBER'), MemberTier.nonPilotMember);
      expect(memberTierFromString('WALKING_CUSTOMER'), MemberTier.walkingCustomer);
      expect(memberTierFromString('COACH'), MemberTier.coach);
    });

    test('fromString defaults to walkingCustomer for unknown values', () {
      expect(memberTierFromString('UNKNOWN'), MemberTier.walkingCustomer);
      expect(memberTierFromString(''), MemberTier.walkingCustomer);
      expect(memberTierFromString('pilot'), MemberTier.walkingCustomer);
    });

    test('toString produces correct API strings', () {
      expect(memberTierToString(MemberTier.pilot), 'PILOT');
      expect(memberTierToString(MemberTier.nonPilotMember), 'NON_PILOT_MEMBER');
      expect(memberTierToString(MemberTier.walkingCustomer), 'WALKING_CUSTOMER');
      expect(memberTierToString(MemberTier.coach), 'COACH');
    });

    test('roundtrip: fromString(toString(tier)) == tier', () {
      for (final tier in MemberTier.values) {
        expect(memberTierFromString(memberTierToString(tier)), tier);
      }
    });
  });

  group('UserResponse with memberTier', () {
    test('parses memberTier from JSON', () {
      final json = _baseUserJson()..['member_tier'] = 'PILOT';
      final user = UserResponse.fromJson(json);
      expect(user.memberTier, MemberTier.pilot);
    });

    test('memberTier is null when absent from JSON', () {
      final json = _baseUserJson();
      final user = UserResponse.fromJson(json);
      expect(user.memberTier, isNull);
    });

    test('memberTier is null when JSON value is null', () {
      final json = _baseUserJson()..['member_tier'] = null;
      final user = UserResponse.fromJson(json);
      expect(user.memberTier, isNull);
    });

    test('parses COACH tier correctly', () {
      final json = _baseUserJson()..['member_tier'] = 'COACH';
      final user = UserResponse.fromJson(json);
      expect(user.memberTier, MemberTier.coach);
    });

    test('parses NON_PILOT_MEMBER tier correctly', () {
      final json = _baseUserJson()..['member_tier'] = 'NON_PILOT_MEMBER';
      final user = UserResponse.fromJson(json);
      expect(user.memberTier, MemberTier.nonPilotMember);
    });
  });
}

Map<String, dynamic> _baseUserJson() => {
      'id': 'u1',
      'full_name': 'Test User',
      'email': 'test@test.com',
      'email_verified': true,
      'phone': '+251911000000',
      'phone_verified': true,
      'role': 'MEMBER',
      'status': 'ACTIVE',
      'totp_enabled': false,
      'created_at': '2025-01-01T00:00:00Z',
    };
