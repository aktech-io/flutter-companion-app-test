import 'package:flutter_test/flutter_test.dart';
import 'package:alpa_tennis/features/auth/domain/models/auth_models.dart';
import 'package:alpa_tennis/features/bookings/domain/models/booking_models.dart';
import 'package:alpa_tennis/features/players/domain/models/player_models.dart';

void main() {
  group('BookingResponse with V2 players', () {
    test('parses players array from JSON', () {
      final json = _baseBookingJson()
        ..['players'] = [
          {
            'id': 'bp1',
            'display_name': 'Captain A',
            'member_tier': 'PILOT',
            'amount_charged': '0.00',
            'is_booker': true,
            'checked_in': false,
          },
          {
            'id': 'bp2',
            'display_name': 'Guest B',
            'member_tier': 'WALKING_CUSTOMER',
            'amount_charged': '500.00',
            'is_booker': false,
            'checked_in': false,
          },
        ];
      final booking = BookingResponse.fromJson(json);
      expect(booking.players.length, 2);
      expect(booking.players[0].displayName, 'Captain A');
      expect(booking.players[0].memberTier, MemberTier.pilot);
      expect(booking.players[0].amountCharged, '0.00');
      expect(booking.players[0].isBooker, true);
      expect(booking.players[1].displayName, 'Guest B');
      expect(booking.players[1].memberTier, MemberTier.walkingCustomer);
      expect(booking.players[1].amountCharged, '500.00');
    });

    test('players defaults to empty list when absent', () {
      final json = _baseBookingJson();
      final booking = BookingResponse.fromJson(json);
      expect(booking.players, isEmpty);
    });

    test('players defaults to empty list when null', () {
      final json = _baseBookingJson()..['players'] = null;
      final booking = BookingResponse.fromJson(json);
      expect(booking.players, isEmpty);
    });

    test('parses coach fields', () {
      final json = _baseBookingJson()
        ..['coach_id'] = 'c1'
        ..['coach_name'] = 'Coach Abebe'
        ..['coaching_fee'] = '300.00';
      final booking = BookingResponse.fromJson(json);
      expect(booking.coachId, 'c1');
      expect(booking.coachName, 'Coach Abebe');
      expect(booking.coachingFee, '300.00');
    });

    test('coach fields are null when absent', () {
      final json = _baseBookingJson();
      final booking = BookingResponse.fromJson(json);
      expect(booking.coachId, isNull);
      expect(booking.coachName, isNull);
      expect(booking.coachingFee, isNull);
    });

    test('backward compat: V1 booking without players still works', () {
      final json = _baseBookingJson()
        ..['guest_names'] = ['Alice', 'Bob']
        ..['guest_count'] = 2;
      final booking = BookingResponse.fromJson(json);
      expect(booking.guestNames, ['Alice', 'Bob']);
      expect(booking.guestCount, 2);
      expect(booking.players, isEmpty);
    });
  });

  group('BookingDetailResponse with V2 fields', () {
    test('parses players in detail response', () {
      final json = _baseDetailJson()
        ..['players'] = [
          {
            'id': 'bp1',
            'display_name': 'Pilot Member',
            'member_tier': 'PILOT',
            'amount_charged': '0.00',
            'is_booker': true,
            'checked_in': true,
          },
        ]
        ..['coach_id'] = 'c1'
        ..['coach_name'] = 'Coach X'
        ..['coaching_fee'] = '250.00';

      final detail = BookingDetailResponse.fromJson(json);
      expect(detail.players.length, 1);
      expect(detail.players[0].checkedIn, true);
      expect(detail.coachId, 'c1');
      expect(detail.coachName, 'Coach X');
      expect(detail.coachingFee, '250.00');
    });

    test('detail response still has all original fields', () {
      final json = _baseDetailJson();
      final detail = BookingDetailResponse.fromJson(json);
      expect(detail.userFullName, 'Test User');
      expect(detail.qrCodeToken, 'qr-token-123');
      expect(detail.players, isEmpty);
    });
  });

  group('Mixed tier booking scenarios', () {
    test('all-pilot booking has zero charges', () {
      final json = _baseBookingJson()
        ..['players'] = [
          {
            'id': 'bp1',
            'display_name': 'Pilot 1',
            'member_tier': 'PILOT',
            'amount_charged': '0.00',
            'is_booker': true,
            'checked_in': false,
          },
          {
            'id': 'bp2',
            'display_name': 'Pilot 2',
            'member_tier': 'PILOT',
            'amount_charged': '0.00',
            'is_booker': false,
            'checked_in': false,
          },
        ]
        ..['final_amount'] = '0.00';
      final booking = BookingResponse.fromJson(json);
      expect(booking.players.every((p) => p.amountCharged == '0.00'), true);
      expect(booking.finalAmount, '0.00');
    });

    test('mixed tier booking has per-player charges', () {
      final json = _baseBookingJson()
        ..['players'] = [
          {
            'id': 'bp1',
            'display_name': 'Pilot',
            'member_tier': 'PILOT',
            'amount_charged': '0.00',
            'is_booker': true,
            'checked_in': false,
          },
          {
            'id': 'bp2',
            'display_name': 'Member',
            'member_tier': 'NON_PILOT_MEMBER',
            'amount_charged': '200.00',
            'is_booker': false,
            'checked_in': false,
          },
          {
            'id': 'bp3',
            'display_name': 'Guest',
            'member_tier': 'WALKING_CUSTOMER',
            'amount_charged': '500.00',
            'is_booker': false,
            'checked_in': false,
          },
        ]
        ..['final_amount'] = '700.00';
      final booking = BookingResponse.fromJson(json);
      expect(booking.players.length, 3);
      // Pilot pays 0, member pays 200, guest pays 500
      expect(booking.players[0].amountCharged, '0.00');
      expect(booking.players[1].amountCharged, '200.00');
      expect(booking.players[2].amountCharged, '500.00');
    });
  });
}

Map<String, dynamic> _baseBookingJson() => {
      'id': 'b1',
      'booking_ref': 'ALPA-001',
      'user_id': 'u1',
      'court_id': 'ct1',
      'court_name': 'Court A',
      'date': '2025-07-01',
      'start_time': '10:00',
      'end_time': '11:00',
      'duration_hours': 1,
      'status': 'CONFIRMED',
      'total_amount': '500.00',
      'discount_amount': '0.00',
      'final_amount': '500.00',
      'rate_type': 'STANDARD',
      'guest_names': <String>[],
      'guest_count': 0,
      'created_at': '2025-07-01T08:00:00Z',
    };

Map<String, dynamic> _baseDetailJson() => {
      ..._baseBookingJson(),
      'user_full_name': 'Test User',
      'ea_employee_id': 'EA001',
      'profile_photo_url': 'https://example.com/photo.jpg',
      'telebirr_ref': 'TB-REF-001',
      'payment_amount': '500.00',
      'qr_code_token': 'qr-token-123',
      'admin_notes': null,
    };
