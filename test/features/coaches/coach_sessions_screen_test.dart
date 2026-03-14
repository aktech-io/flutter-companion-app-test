import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:alpa_tennis/features/coaches/domain/models/coach_models.dart';
import 'package:alpa_tennis/features/coaches/presentation/providers/coaches_provider.dart';
import 'package:alpa_tennis/features/coaches/presentation/screens/coach_sessions_screen.dart';

void main() {
  group('CoachSessionsScreen', () {
    testWidgets('shows empty state when no pending sessions', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            pendingSessionsProvider.overrideWith(
              (ref) => Future.value(<CoachSession>[]),
            ),
          ],
          child: const MaterialApp(home: CoachSessionsScreen()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('No pending sessions'), findsOneWidget);
    });

    testWidgets('shows session cards with accept/decline buttons', (tester) async {
      final sessions = [
        CoachSession(
          bookingId: 'b1',
          bookingRef: 'ALPA-001',
          bookerName: 'Captain Smith',
          courtName: 'Court A',
          date: '2025-07-01',
          startTime: '10:00',
          endTime: '11:00',
          durationHours: 1,
          status: 'PENDING',
        ),
      ];

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            pendingSessionsProvider.overrideWith(
              (ref) => Future.value(sessions),
            ),
          ],
          child: const MaterialApp(home: CoachSessionsScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Captain Smith'), findsOneWidget);
      expect(find.text('Court A'), findsOneWidget);
      expect(find.text('ALPA-001'), findsOneWidget);
      expect(find.text('Accept'), findsOneWidget);
      expect(find.text('Decline'), findsOneWidget);
    });

    testWidgets('shows multiple sessions', (tester) async {
      final sessions = [
        CoachSession(
          bookingId: 'b1',
          bookerName: 'Player 1',
          courtName: 'Court A',
          date: '2025-07-01',
          startTime: '10:00',
          endTime: '11:00',
          durationHours: 1,
          status: 'PENDING',
        ),
        CoachSession(
          bookingId: 'b2',
          bookerName: 'Player 2',
          courtName: 'Court B',
          date: '2025-07-02',
          startTime: '14:00',
          endTime: '16:00',
          durationHours: 2,
          status: 'PENDING',
        ),
      ];

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            pendingSessionsProvider.overrideWith(
              (ref) => Future.value(sessions),
            ),
          ],
          child: const MaterialApp(home: CoachSessionsScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Player 1'), findsOneWidget);
      expect(find.text('Player 2'), findsOneWidget);
      expect(find.text('Accept'), findsNWidgets(2));
      expect(find.text('Decline'), findsNWidgets(2));
    });

    testWidgets('shows app bar title "My Sessions"', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            pendingSessionsProvider.overrideWith(
              (ref) => Future.value(<CoachSession>[]),
            ),
          ],
          child: const MaterialApp(home: CoachSessionsScreen()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('My Sessions'), findsOneWidget);
    });

    testWidgets('shows duration info', (tester) async {
      final sessions = [
        CoachSession(
          bookingId: 'b1',
          bookerName: 'Player',
          date: '2025-07-01',
          startTime: '14:00',
          endTime: '16:00',
          durationHours: 2,
          status: 'PENDING',
        ),
      ];

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            pendingSessionsProvider.overrideWith(
              (ref) => Future.value(sessions),
            ),
          ],
          child: const MaterialApp(home: CoachSessionsScreen()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('2hr'), findsOneWidget);
    });
  });
}
