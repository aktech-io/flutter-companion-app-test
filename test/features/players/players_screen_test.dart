import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:alpa_tennis/features/players/domain/models/player_models.dart';
import 'package:alpa_tennis/features/players/presentation/providers/players_provider.dart';
import 'package:alpa_tennis/features/players/presentation/screens/players_screen.dart';

void main() {
  group('PlayersScreen', () {
    testWidgets('shows empty state when no players', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            savedPlayersProvider.overrideWith(
              (ref) => Future.value(<SavedPlayer>[]),
            ),
          ],
          child: const MaterialApp(home: PlayersScreen()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('No saved players'), findsOneWidget);
      expect(find.text('Add players you frequently book with'), findsOneWidget);
    });

    testWidgets('shows player list when players exist', (tester) async {
      final players = [
        SavedPlayer(
          id: 'p1',
          displayName: 'John Doe',
          phone: '+251911111111',
          relationship: 'Friend',
          timesPlayed: 3,
          createdAt: '2025-01-01T00:00:00Z',
        ),
        SavedPlayer(
          id: 'p2',
          displayName: 'Jane Smith',
          timesPlayed: 7,
          createdAt: '2025-02-01T00:00:00Z',
        ),
      ];

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            savedPlayersProvider.overrideWith(
              (ref) => Future.value(players),
            ),
          ],
          child: const MaterialApp(home: PlayersScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('John Doe'), findsOneWidget);
      expect(find.text('Jane Smith'), findsOneWidget);
      expect(find.text('My Players'), findsOneWidget);
    });

    testWidgets('shows FAB to add player', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            savedPlayersProvider.overrideWith(
              (ref) => Future.value(<SavedPlayer>[]),
            ),
          ],
          child: const MaterialApp(home: PlayersScreen()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(FloatingActionButton), findsOneWidget);
      expect(find.byIcon(Icons.person_add), findsOneWidget);
    });

    testWidgets('tapping FAB opens form sheet', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            savedPlayersProvider.overrideWith(
              (ref) => Future.value(<SavedPlayer>[]),
            ),
          ],
          child: const MaterialApp(home: PlayersScreen()),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      expect(find.text('Add Player'), findsWidgets);
      expect(find.text('Display Name'), findsOneWidget);
    });

    testWidgets('shows linked icon for linked players', (tester) async {
      final players = [
        SavedPlayer(
          id: 'p1',
          displayName: 'Linked Player',
          linkedUserId: 'u5',
          timesPlayed: 1,
          createdAt: '2025-01-01T00:00:00Z',
        ),
      ];

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            savedPlayersProvider.overrideWith(
              (ref) => Future.value(players),
            ),
          ],
          child: const MaterialApp(home: PlayersScreen()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.link), findsOneWidget);
    });

    testWidgets('shows loading indicator while loading', (tester) async {
      // Use a Completer that never completes to simulate loading
      final completer = Completer<List<SavedPlayer>>();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            savedPlayersProvider.overrideWith(
              (ref) => completer.future,
            ),
          ],
          child: const MaterialApp(home: PlayersScreen()),
        ),
      );
      await tester.pump();
      expect(find.text('Loading players...'), findsOneWidget);
      // Complete to avoid pending timer
      completer.complete(<SavedPlayer>[]);
      await tester.pumpAndSettle();
    });

    testWidgets('shows player details (phone, relationship, games)', (tester) async {
      final players = [
        SavedPlayer(
          id: 'p1',
          displayName: 'John Doe',
          phone: '+251911111111',
          relationship: 'Friend',
          timesPlayed: 5,
          createdAt: '2025-01-01T00:00:00Z',
        ),
      ];

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            savedPlayersProvider.overrideWith(
              (ref) => Future.value(players),
            ),
          ],
          child: const MaterialApp(home: PlayersScreen()),
        ),
      );
      await tester.pumpAndSettle();
      // Should show phone, relationship, and games count
      expect(find.textContaining('+251911111111'), findsOneWidget);
      expect(find.textContaining('Friend'), findsOneWidget);
      expect(find.textContaining('5 games'), findsOneWidget);
    });
  });
}
