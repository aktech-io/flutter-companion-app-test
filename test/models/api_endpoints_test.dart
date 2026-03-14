import 'package:flutter_test/flutter_test.dart';
import 'package:alpa_tennis/core/constants/api_endpoints.dart';

void main() {
  group('Player endpoints', () {
    test('myPlayers is correct', () {
      expect(ApiEndpoints.myPlayers, '/me/players');
    });

    test('myPlayer builds with id', () {
      expect(ApiEndpoints.myPlayer('p123'), '/me/players/p123');
    });

    test('myPlayersLookup is correct', () {
      expect(ApiEndpoints.myPlayersLookup, '/me/players/lookup');
    });

    test('bookingPlayers builds with booking id', () {
      expect(ApiEndpoints.bookingPlayers('b456'), '/bookings/b456/players');
    });
  });

  group('Coach endpoints', () {
    test('coaches list is correct', () {
      expect(ApiEndpoints.coaches, '/coaches');
    });

    test('coach builds with id', () {
      expect(ApiEndpoints.coach('c1'), '/coaches/c1');
    });

    test('coachSchedule builds with id', () {
      expect(ApiEndpoints.coachSchedule('c1'), '/coaches/c1/schedule');
    });

    test('coachSessionsPending is correct', () {
      expect(ApiEndpoints.coachSessionsPending, '/coach/sessions/pending');
    });

    test('coachSessionAccept builds with booking id', () {
      expect(
        ApiEndpoints.coachSessionAccept('b1'),
        '/coach/sessions/b1/accept',
      );
    });

    test('coachSessionDecline builds with booking id', () {
      expect(
        ApiEndpoints.coachSessionDecline('b1'),
        '/coach/sessions/b1/decline',
      );
    });
  });

  group('Existing endpoints unchanged', () {
    test('bookings endpoints still work', () {
      expect(ApiEndpoints.bookings, '/bookings');
      expect(ApiEndpoints.booking('b1'), '/bookings/b1');
      expect(ApiEndpoints.bookingCancel('b1'), '/bookings/b1/cancel');
    });

    test('auth endpoints still work', () {
      expect(ApiEndpoints.login, '/auth/login');
      expect(ApiEndpoints.me, '/auth/me');
    });

    test('credits endpoints still work', () {
      expect(ApiEndpoints.myCredits, '/me/credits');
    });
  });
}
