import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../domain/models/court_models.dart';
import '../providers/courts_provider.dart';

class CourtsScreen extends ConsumerWidget {
  const CourtsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final courtsAsync = ref.watch(courtsProvider);

    return courtsAsync.when(
      loading: () => const LoadingIndicator(message: 'Loading courts...'),
      error: (error, _) => ErrorView(
        message: error.toString(),
        onRetry: () => ref.invalidate(courtsProvider),
      ),
      data: (courts) {
        if (courts.isEmpty) {
          return const EmptyState(
            icon: Icons.sports_tennis,
            title: 'No courts found',
            subtitle: 'Courts will appear here once configured.',
          );
        }

        return RefreshIndicator(
          onRefresh: () async => ref.invalidate(courtsProvider),
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: courts.length,
            itemBuilder: (context, index) =>
                _CourtCard(court: courts[index]),
          ),
        );
      },
    );
  }
}

class _CourtCard extends StatelessWidget {
  final CourtResponse court;

  const _CourtCard({required this.court});

  @override
  Widget build(BuildContext context) {
    final statusStr = courtStatusToString(court.status);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _showCourtDetail(context),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.sports_tennis,
                        color: AppColors.primary, size: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          court.displayName,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                            color: AppColors.foreground,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          court.name,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.mutedForeground,
                          ),
                        ),
                      ],
                    ),
                  ),
                  StatusBadge.fromStatus(statusStr),
                ],
              ),
              if (court.description != null) ...[
                const SizedBox(height: 12),
                Text(
                  court.description!,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.cardForeground,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              const SizedBox(height: 12),
              const Divider(height: 1),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.schedule,
                      size: 14, color: AppColors.mutedForeground),
                  const SizedBox(width: 4),
                  Text(
                    court.operatingHours.summary,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.mutedForeground,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showCourtDetail(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.85,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (ctx, scrollController) => SingleChildScrollView(
          controller: scrollController,
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.muted,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                court.displayName,
                style: const TextStyle(
                  fontFamily: 'Sora',
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.foreground,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  StatusBadge.fromStatus(courtStatusToString(court.status)),
                  const SizedBox(width: 8),
                  Text(
                    court.name,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.mutedForeground,
                    ),
                  ),
                ],
              ),
              if (court.description != null) ...[
                const SizedBox(height: 16),
                Text(
                  court.description!,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.cardForeground,
                  ),
                ),
              ],
              const SizedBox(height: 24),
              const Text(
                'Operating Hours',
                style: TextStyle(
                  fontFamily: 'Sora',
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.foreground,
                ),
              ),
              const SizedBox(height: 12),
              _buildHoursRow('Monday', court.operatingHours.monday),
              _buildHoursRow('Tuesday', court.operatingHours.tuesday),
              _buildHoursRow('Wednesday', court.operatingHours.wednesday),
              _buildHoursRow('Thursday', court.operatingHours.thursday),
              _buildHoursRow('Friday', court.operatingHours.friday),
              _buildHoursRow('Saturday', court.operatingHours.saturday),
              _buildHoursRow('Sunday', court.operatingHours.sunday),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHoursRow(String day, DayHours? hours) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(
              day,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.cardForeground,
              ),
            ),
          ),
          Text(
            hours != null ? '${hours.start} - ${hours.end}' : 'Closed',
            style: TextStyle(
              fontSize: 13,
              color: hours != null
                  ? AppColors.cardForeground
                  : AppColors.mutedForeground,
            ),
          ),
        ],
      ),
    );
  }
}
