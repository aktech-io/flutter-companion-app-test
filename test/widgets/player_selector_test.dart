import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mocktail/mocktail.dart';
import 'package:alpa_tennis/features/auth/domain/models/auth_models.dart';
import 'package:alpa_tennis/features/auth/presentation/providers/auth_provider.dart';
import 'package:alpa_tennis/features/bookings/presentation/widgets/player_selector.dart';
import 'package:alpa_tennis/features/players/domain/models/player_models.dart';
import 'package:alpa_tennis/features/players/presentation/providers/players_provider.dart';
import 'package:alpa_tennis/features/auth/data/auth_service.dart';

class MockAuthService extends Mock implements AuthService {}

void main() {
  group('SelectedPlayer', () {
    test('toJson includes savedPlayerId when present', () {
      final sp = SelectedPlayer(
        savedPlayerId: 'p1',
        displayName: 'John',
        memberTier: MemberTier.pilot,
      );
      final json = sp.toJson();
      expect(json['saved_player_id'], 'p1');
      expect(json['display_name'], 'John');
      expect(json['member_tier'], 'PILOT');
    });

    test('toJson omits savedPlayerId when null', () {
      final sp = SelectedPlayer(
        displayName: 'Guest',
        memberTier: MemberTier.walkingCustomer,
      );
      final json = sp.toJson();
      expect(json.containsKey('saved_player_id'), false);
      expect(json['display_name'], 'Guest');
      expect(json['member_tier'], 'WALKING_CUSTOMER');
    });

    test('toJson omits memberTier when null', () {
      final sp = SelectedPlayer(displayName: 'Unknown');
      final json = sp.toJson();
      expect(json.containsKey('member_tier'), false);
      expect(json['display_name'], 'Unknown');
    });
  });

  group('PlayerSelector widget', () {
    late List<SelectedPlayer> capturedPlayers;

    Widget buildSelector() {
      capturedPlayers = [];
      final mockAuthService = MockAuthService();

      return ProviderScope(
        overrides: [
          authProvider.overrideWith(
            (ref) => _FakeAuthNotifier(mockAuthService),
          ),
          savedPlayersProvider.overrideWith(
            (ref) => Future.value(<SavedPlayer>[]),
          ),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: PlayerSelector(
              onChanged: (players) => capturedPlayers = players,
            ),
          ),
        ),
      );
    }

    testWidgets('renders "Who\'s Playing?" header', (tester) async {
      await tester.pumpWidget(buildSelector());
      await tester.pumpAndSettle();
      expect(find.text("Who's Playing?"), findsOneWidget);
    });

    testWidgets('auto-adds current user as first player', (tester) async {
      await tester.pumpWidget(buildSelector());
      await tester.pumpAndSettle();
      expect(find.text('Captain Test'), findsOneWidget);
      expect(find.text('You'), findsOneWidget);
      expect(capturedPlayers.length, 1);
      expect(capturedPlayers[0].displayName, 'Captain Test');
      expect(capturedPlayers[0].memberTier, MemberTier.pilot);
    });

    testWidgets('shows "Add Player" button', (tester) async {
      await tester.pumpWidget(buildSelector());
      await tester.pumpAndSettle();
      expect(find.text('Add Player'), findsOneWidget);
    });

    testWidgets('shows player count as 1/4', (tester) async {
      await tester.pumpWidget(buildSelector());
      await tester.pumpAndSettle();
      expect(find.text('1/4'), findsOneWidget);
    });

    testWidgets('shows tier badge for pilot user', (tester) async {
      await tester.pumpWidget(buildSelector());
      await tester.pumpAndSettle();
      expect(find.text('Pilot'), findsOneWidget);
    });

    testWidgets('tapping "Add Player" opens bottom sheet', (tester) async {
      await tester.pumpWidget(buildSelector());
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add Player'));
      // Pump multiple frames to let the bottom sheet animate in
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Or add a guest'), findsOneWidget);
    });
  });
}

class _FakeAuthNotifier extends AuthNotifier {
  _FakeAuthNotifier(super.authService);

  @override
  AuthState get state => AuthState(
        user: UserResponse(
          id: 'u1',
          fullName: 'Captain Test',
          email: 'test@test.com',
          emailVerified: true,
          phone: '+251911000000',
          phoneVerified: true,
          role: UserRole.member,
          status: UserStatus.active,
          totpEnabled: false,
          memberTier: MemberTier.pilot,
          createdAt: '2025-01-01T00:00:00Z',
        ),
      );
}
