import 'package:flutter_test/flutter_test.dart';
import 'package:alpa_tennis/features/profile/data/profile_service.dart';

void main() {
  group('ProfileResponse with memberTier', () {
    test('parses memberTier from JSON', () {
      final json = _baseProfileJson()..['member_tier'] = 'PILOT';
      final profile = ProfileResponse.fromJson(json);
      expect(profile.memberTier, 'PILOT');
    });

    test('memberTier is null when absent', () {
      final json = _baseProfileJson();
      final profile = ProfileResponse.fromJson(json);
      expect(profile.memberTier, isNull);
    });

    test('parses all tier strings', () {
      for (final tier in ['PILOT', 'NON_PILOT_MEMBER', 'WALKING_CUSTOMER', 'COACH']) {
        final json = _baseProfileJson()..['member_tier'] = tier;
        final profile = ProfileResponse.fromJson(json);
        expect(profile.memberTier, tier);
      }
    });

    test('preserves other fields unchanged', () {
      final json = _baseProfileJson()..['member_tier'] = 'COACH';
      final profile = ProfileResponse.fromJson(json);
      expect(profile.id, 'u1');
      expect(profile.fullName, 'Test User');
      expect(profile.role, 'MEMBER');
      expect(profile.totpEnabled, false);
    });
  });
}

Map<String, dynamic> _baseProfileJson() => {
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
      'updated_at': '2025-01-01T00:00:00Z',
    };
