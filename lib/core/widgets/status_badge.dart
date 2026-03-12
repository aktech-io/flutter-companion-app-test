import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class StatusBadge extends StatelessWidget {
  final String label;
  final StatusBadgeVariant variant;

  const StatusBadge({
    super.key,
    required this.label,
    this.variant = StatusBadgeVariant.info,
  });

  factory StatusBadge.fromStatus(String status) {
    final variant = switch (status.toUpperCase()) {
      'ACTIVE' || 'CONFIRMED' || 'COMPLETED' || 'PAID' => StatusBadgeVariant.success,
      'PENDING' || 'UPCOMING' => StatusBadgeVariant.warning,
      'INACTIVE' || 'CANCELLED' || 'FAILED' || 'SUSPENDED' => StatusBadgeVariant.destructive,
      'MAINTENANCE' || 'NO_SHOW' => StatusBadgeVariant.muted,
      _ => StatusBadgeVariant.info,
    };
    return StatusBadge(label: status, variant: variant);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: variant.backgroundColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: variant.textColor,
        ),
      ),
    );
  }
}

enum StatusBadgeVariant { success, warning, destructive, info, muted }

extension on StatusBadgeVariant {
  Color get backgroundColor => switch (this) {
        StatusBadgeVariant.success => AppColors.success.withValues(alpha: 0.12),
        StatusBadgeVariant.warning => AppColors.warning.withValues(alpha: 0.12),
        StatusBadgeVariant.destructive => AppColors.destructive.withValues(alpha: 0.12),
        StatusBadgeVariant.info => AppColors.info.withValues(alpha: 0.12),
        StatusBadgeVariant.muted => AppColors.muted,
      };

  Color get textColor => switch (this) {
        StatusBadgeVariant.success => AppColors.success,
        StatusBadgeVariant.warning => AppColors.warning,
        StatusBadgeVariant.destructive => AppColors.destructive,
        StatusBadgeVariant.info => AppColors.info,
        StatusBadgeVariant.muted => AppColors.mutedForeground,
      };
}
