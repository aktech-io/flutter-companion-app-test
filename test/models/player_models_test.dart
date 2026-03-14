import 'package:flutter_test/flutter_test.dart';
import 'package:alpa_tennis/features/auth/domain/models/auth_models.dart';
import 'package:alpa_tennis/features/players/domain/models/player_models.dart';

void main() {
  group('SavedPlayer', () {
    test('parses full JSON correctly', () {
      final json = {
        'id': 'p1',
        'display_name': 'John Doe',
        'phone': '+251911111111',
        'relationship': 'Friend',
        'linked_user_id': 'u2',
        'times_played': 5,
        'created_at': '2025-06-01T00:00:00Z',
      };
      final player = SavedPlayer.fromJson(json);
      expect(player.id, 'p1');
      expect(player.displayName, 'John Doe');
      expect(player.phone, '+251911111111');
      expect(player.relationship, 'Friend');
      expect(player.linkedUserId, 'u2');
      expect(player.timesPlayed, 5);
      expect(player.createdAt, '2025-06-01T00:00:00Z');
    });

    test('handles missing optional fields', () {
      final json = {
        'id': 'p2',
        'display_name': 'Jane',
        'created_at': '2025-06-01T00:00:00Z',
      };
      final player = SavedPlayer.fromJson(json);
      expect(player.phone, isNull);
      expect(player.relationship, isNull);
      expect(player.linkedUserId, isNull);
      expect(player.timesPlayed, 0);
    });
  });

  group('PlayerLookupResult', () {
    test('parses with member tier', () {
      final json = {
        'user_id': 'u3',
        'full_name': 'Captain Smith',
        'phone': '+251922222222',
        'member_tier': 'PILOT',
        'profile_photo_url': 'https://example.com/photo.jpg',
      };
      final result = PlayerLookupResult.fromJson(json);
      expect(result.userId, 'u3');
      expect(result.fullName, 'Captain Smith');
      expect(result.memberTier, MemberTier.pilot);
      expect(result.profilePhotoUrl, 'https://example.com/photo.jpg');
    });

    test('handles null member tier', () {
      final json = {
        'user_id': 'u4',
        'full_name': 'Guest User',
      };
      final result = PlayerLookupResult.fromJson(json);
      expect(result.memberTier, isNull);
      expect(result.phone, isNull);
    });
  });

  group('BookingPlayer', () {
    test('parses full JSON', () {
      final json = {
        'id': 'bp1',
        'display_name': 'Captain Jones',
        'member_tier': 'PILOT',
        'amount_charged': '0.00',
        'is_booker': true,
        'checked_in': false,
        'profile_photo_url': 'https://example.com/jones.jpg',
      };
      final bp = BookingPlayer.fromJson(json);
      expect(bp.id, 'bp1');
      expect(bp.displayName, 'Captain Jones');
      expect(bp.memberTier, MemberTier.pilot);
      expect(bp.amountCharged, '0.00');
      expect(bp.isBooker, true);
      expect(bp.checkedIn, false);
    });

    test('parses WALKING_CUSTOMER with charge', () {
      final json = {
        'id': 'bp2',
        'display_name': 'Guest Player',
        'member_tier': 'WALKING_CUSTOMER',
        'amount_charged': '500.00',
        'is_booker': false,
        'checked_in': false,
      };
      final bp = BookingPlayer.fromJson(json);
      expect(bp.memberTier, MemberTier.walkingCustomer);
      expect(bp.amountCharged, '500.00');
      expect(bp.isBooker, false);
    });

    test('defaults for missing booleans', () {
      final json = {
        'id': 'bp3',
        'display_name': 'Minimal',
      };
      final bp = BookingPlayer.fromJson(json);
      expect(bp.isBooker, false);
      expect(bp.checkedIn, false);
      expect(bp.memberTier, isNull);
      expect(bp.amountCharged, isNull);
    });
  });
}
