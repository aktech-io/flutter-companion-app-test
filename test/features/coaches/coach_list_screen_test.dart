import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:alpa_tennis/features/coaches/domain/models/coach_models.dart';
import 'package:alpa_tennis/features/coaches/presentation/providers/coaches_provider.dart';
import 'package:alpa_tennis/features/coaches/presentation/screens/coach_list_screen.dart';

void main() {
  group('CoachListScreen', () {
    testWidgets('shows empty state when no coaches', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            coachesListProvider.overrideWith(
              (ref) => Future.value(<Coach>[]),
            ),
          ],
          child: const MaterialApp(home: CoachListScreen()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('No coaches available'), findsOneWidget);
    });

    testWidgets('shows coach cards when coaches exist', (tester) async {
      final coaches = [
        Coach(
          id: 'c1',
          userId: 'u1',
          fullName: 'Coach Abebe',
          bio: 'Expert coach',
          specialties: ['Serve', 'Backhand'],
          coachingFeePerHour: '300.00',
          availableForBooking: true,
          createdAt: '2025-01-01T00:00:00Z',
        ),
        Coach(
          id: 'c2',
          userId: 'u2',
          fullName: 'Coach Kebede',
          specialties: ['Doubles'],
          coachingFeePerHour: '250.00',
          availableForBooking: false,
          createdAt: '2025-01-15T00:00:00Z',
        ),
      ];

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            coachesListProvider.overrideWith(
              (ref) => Future.value(coaches),
            ),
          ],
          child: const MaterialApp(home: CoachListScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Coach Abebe'), findsOneWidget);
      expect(find.text('Coach Kebede'), findsOneWidget);
      expect(find.text('300.00 ETB/hr'), findsOneWidget);
      expect(find.text('250.00 ETB/hr'), findsOneWidget);
    });

    testWidgets('shows "Available" badge for available coaches', (tester) async {
      final coaches = [
        Coach(
          id: 'c1',
          userId: 'u1',
          fullName: 'Coach Available',
          specialties: [],
          availableForBooking: true,
          createdAt: '2025-01-01T00:00:00Z',
        ),
        Coach(
          id: 'c2',
          userId: 'u2',
          fullName: 'Coach Busy',
          specialties: [],
          availableForBooking: false,
          createdAt: '2025-01-01T00:00:00Z',
        ),
      ];

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            coachesListProvider.overrideWith(
              (ref) => Future.value(coaches),
            ),
          ],
          child: const MaterialApp(home: CoachListScreen()),
        ),
      );
      await tester.pumpAndSettle();
      // Only 1 "Available" badge (for the available coach)
      expect(find.text('Available'), findsOneWidget);
    });

    testWidgets('shows specialty chips', (tester) async {
      final coaches = [
        Coach(
          id: 'c1',
          userId: 'u1',
          fullName: 'Coach Specialty',
          specialties: ['Serve', 'Volley', 'Footwork'],
          availableForBooking: true,
          createdAt: '2025-01-01T00:00:00Z',
        ),
      ];

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            coachesListProvider.overrideWith(
              (ref) => Future.value(coaches),
            ),
          ],
          child: const MaterialApp(home: CoachListScreen()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Serve'), findsOneWidget);
      expect(find.text('Volley'), findsOneWidget);
      expect(find.text('Footwork'), findsOneWidget);
    });

    testWidgets('shows loading state', (tester) async {
      final completer = Completer<List<Coach>>();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            coachesListProvider.overrideWith(
              (ref) => completer.future,
            ),
          ],
          child: const MaterialApp(home: CoachListScreen()),
        ),
      );
      await tester.pump();
      expect(find.text('Loading coaches...'), findsOneWidget);
      completer.complete(<Coach>[]);
      await tester.pumpAndSettle();
    });

    testWidgets('shows app bar title "Coaches"', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            coachesListProvider.overrideWith(
              (ref) => Future.value(<Coach>[]),
            ),
          ],
          child: const MaterialApp(home: CoachListScreen()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Coaches'), findsOneWidget);
    });
  });
}
