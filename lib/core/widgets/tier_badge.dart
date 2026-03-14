import 'package:flutter/material.dart';
import '../../features/auth/domain/models/auth_models.dart';

class TierBadge extends StatelessWidget {
  final MemberTier tier;
  final double fontSize;

  const TierBadge({super.key, required this.tier, this.fontSize = 12});

  @override
  Widget build(BuildContext context) {
    final config = _tierConfig(tier);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: config.color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(config.icon, size: fontSize + 2, color: config.color),
          const SizedBox(width: 4),
          Text(
            config.label,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w600,
              color: config.color,
            ),
          ),
        ],
      ),
    );
  }

  static _TierConfig _tierConfig(MemberTier tier) {
    switch (tier) {
      case MemberTier.pilot:
        return _TierConfig(
          label: 'Pilot',
          icon: Icons.flight,
          color: const Color(0xFF1B3A5C),
        );
      case MemberTier.nonPilotMember:
        return _TierConfig(
          label: 'Member',
          icon: Icons.card_membership,
          color: const Color(0xFF2E75B6),
        );
      case MemberTier.walkingCustomer:
        return _TierConfig(
          label: 'Guest',
          icon: Icons.person_outline,
          color: const Color(0xFFE8A020),
        );
      case MemberTier.coach:
        return _TierConfig(
          label: 'Coach',
          icon: Icons.sports,
          color: const Color(0xFF16A34A),
        );
    }
  }

  static String tierLabel(MemberTier tier) => _tierConfig(tier).label;
}

class _TierConfig {
  final String label;
  final IconData icon;
  final Color color;

  const _TierConfig({
    required this.label,
    required this.icon,
    required this.color,
  });
}
