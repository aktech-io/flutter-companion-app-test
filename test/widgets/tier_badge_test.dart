import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:alpa_tennis/core/widgets/tier_badge.dart';
import 'package:alpa_tennis/features/auth/domain/models/auth_models.dart';

void main() {
  Widget buildBadge(MemberTier tier, {double fontSize = 12}) {
    return MaterialApp(
      home: Scaffold(
        body: TierBadge(tier: tier, fontSize: fontSize),
      ),
    );
  }

  group('TierBadge widget', () {
    testWidgets('displays "Pilot" for PILOT tier', (tester) async {
      await tester.pumpWidget(buildBadge(MemberTier.pilot));
      expect(find.text('Pilot'), findsOneWidget);
      expect(find.byIcon(Icons.flight), findsOneWidget);
    });

    testWidgets('displays "Member" for NON_PILOT_MEMBER tier', (tester) async {
      await tester.pumpWidget(buildBadge(MemberTier.nonPilotMember));
      expect(find.text('Member'), findsOneWidget);
      expect(find.byIcon(Icons.card_membership), findsOneWidget);
    });

    testWidgets('displays "Guest" for WALKING_CUSTOMER tier', (tester) async {
      await tester.pumpWidget(buildBadge(MemberTier.walkingCustomer));
      expect(find.text('Guest'), findsOneWidget);
      expect(find.byIcon(Icons.person_outline), findsOneWidget);
    });

    testWidgets('displays "Coach" for COACH tier', (tester) async {
      await tester.pumpWidget(buildBadge(MemberTier.coach));
      expect(find.text('Coach'), findsOneWidget);
      expect(find.byIcon(Icons.sports), findsOneWidget);
    });

    testWidgets('renders all tiers without errors', (tester) async {
      for (final tier in MemberTier.values) {
        await tester.pumpWidget(buildBadge(tier));
        // Should find exactly one TierBadge
        expect(find.byType(TierBadge), findsOneWidget);
      }
    });

    testWidgets('custom fontSize is applied', (tester) async {
      await tester.pumpWidget(buildBadge(MemberTier.pilot, fontSize: 16));
      final textWidget = tester.widget<Text>(find.text('Pilot'));
      expect(textWidget.style?.fontSize, 16);
    });
  });

  group('TierBadge.tierLabel static method', () {
    test('returns correct labels for all tiers', () {
      expect(TierBadge.tierLabel(MemberTier.pilot), 'Pilot');
      expect(TierBadge.tierLabel(MemberTier.nonPilotMember), 'Member');
      expect(TierBadge.tierLabel(MemberTier.walkingCustomer), 'Guest');
      expect(TierBadge.tierLabel(MemberTier.coach), 'Coach');
    });
  });
}
