import 'package:flutter_test/flutter_test.dart';
import 'package:alpa_tennis/features/coaches/domain/models/coach_models.dart';

void main() {
  group('Coach', () {
    test('parses full JSON', () {
      final json = {
        'id': 'c1',
        'user_id': 'u10',
        'full_name': 'Coach Abebe',
        'bio': 'Professional tennis coach with 10 years experience',
        'specialties': ['Serve', 'Backhand', 'Doubles'],
        'coaching_fee_per_hour': '300.00',
        'available_for_booking': true,
        'profile_photo_url': 'https://example.com/coach.jpg',
        'created_at': '2025-01-15T00:00:00Z',
      };
      final coach = Coach.fromJson(json);
      expect(coach.id, 'c1');
      expect(coach.userId, 'u10');
      expect(coach.fullName, 'Coach Abebe');
      expect(coach.bio, 'Professional tennis coach with 10 years experience');
      expect(coach.specialties, ['Serve', 'Backhand', 'Doubles']);
      expect(coach.coachingFeePerHour, '300.00');
      expect(coach.availableForBooking, true);
      expect(coach.profilePhotoUrl, 'https://example.com/coach.jpg');
    });

    test('handles missing optional fields', () {
      final json = {
        'id': 'c2',
        'user_id': 'u11',
        'full_name': 'Coach Minimal',
        'created_at': '2025-01-15T00:00:00Z',
      };
      final coach = Coach.fromJson(json);
      expect(coach.bio, isNull);
      expect(coach.specialties, isEmpty);
      expect(coach.coachingFeePerHour, isNull);
      expect(coach.availableForBooking, true); // default
      expect(coach.profilePhotoUrl, isNull);
    });

    test('unavailable coach', () {
      final json = {
        'id': 'c3',
        'user_id': 'u12',
        'full_name': 'Coach Unavailable',
        'available_for_booking': false,
        'created_at': '2025-01-15T00:00:00Z',
      };
      final coach = Coach.fromJson(json);
      expect(coach.availableForBooking, false);
    });
  });

  group('CoachAvailability', () {
    test('parses correctly', () {
      final json = {
        'id': 'a1',
        'day_of_week': 1,
        'start_time': '08:00',
        'end_time': '12:00',
      };
      final avail = CoachAvailability.fromJson(json);
      expect(avail.id, 'a1');
      expect(avail.dayOfWeek, 1);
      expect(avail.startTime, '08:00');
      expect(avail.endTime, '12:00');
    });

    test('parses weekend day', () {
      final json = {
        'id': 'a2',
        'day_of_week': 7,
        'start_time': '09:00',
        'end_time': '17:00',
      };
      final avail = CoachAvailability.fromJson(json);
      expect(avail.dayOfWeek, 7);
    });
  });

  group('CoachSession', () {
    test('parses full JSON', () {
      final json = {
        'booking_id': 'b1',
        'booking_ref': 'ALPA-001',
        'booker_name': 'Captain Smith',
        'court_name': 'Court A',
        'date': '2025-07-01',
        'start_time': '10:00',
        'end_time': '11:00',
        'duration_hours': 1,
        'status': 'PENDING',
      };
      final session = CoachSession.fromJson(json);
      expect(session.bookingId, 'b1');
      expect(session.bookingRef, 'ALPA-001');
      expect(session.bookerName, 'Captain Smith');
      expect(session.courtName, 'Court A');
      expect(session.date, '2025-07-01');
      expect(session.startTime, '10:00');
      expect(session.endTime, '11:00');
      expect(session.durationHours, 1);
      expect(session.status, 'PENDING');
    });

    test('handles missing optional fields', () {
      final json = {
        'booking_id': 'b2',
        'date': '2025-07-02',
        'start_time': '14:00',
        'end_time': '16:00',
        'duration_hours': 2,
        'status': 'ACCEPTED',
      };
      final session = CoachSession.fromJson(json);
      expect(session.bookingRef, isNull);
      expect(session.bookerName, isNull);
      expect(session.courtName, isNull);
      expect(session.durationHours, 2);
    });
  });
}
