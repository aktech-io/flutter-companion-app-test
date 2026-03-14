import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../../../core/widgets/error_view.dart';
import '../../domain/models/coach_models.dart';
import '../providers/coaches_provider.dart';

class CoachProfileScreen extends ConsumerWidget {
  final String coachId;

  const CoachProfileScreen({super.key, required this.coachId});

  static const _navy = Color(0xFF1B3A5C);
  static const _amber = Color(0xFFE8A020);
  static const _green = Color(0xFF16A34A);

  static const _dayNames = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coachAsync = ref.watch(coachDetailProvider(coachId));
    final scheduleAsync = ref.watch(coachScheduleProvider(coachId));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.card,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: _navy),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Coach Profile',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: _navy,
          ),
        ),
      ),
      body: coachAsync.when(
        loading: () => const LoadingIndicator(message: 'Loading coach...'),
        error: (e, _) => ErrorView(
          message: e.toString(),
          onRetry: () => ref.invalidate(coachDetailProvider(coachId)),
        ),
        data: (coach) => _buildBody(context, coach, scheduleAsync),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    Coach coach,
    AsyncValue<List<CoachAvailability>> scheduleAsync,
  ) {
    final initials = coach.fullName
        .split(' ')
        .where((w) => w.isNotEmpty)
        .take(2)
        .map((w) => w[0].toUpperCase())
        .join();

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Profile header
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [_navy, Color(0xFF2A5080)],
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 36,
                        backgroundColor: _green.withValues(alpha: 0.2),
                        child: coach.profilePhotoUrl != null
                            ? ClipOval(
                                child: Image.network(
                                  coach.profilePhotoUrl!,
                                  width: 72,
                                  height: 72,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Text(
                                    initials,
                                    style: GoogleFonts.montserrat(
                                      fontSize: 24,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              )
                            : Text(
                                initials,
                                style: GoogleFonts.montserrat(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        coach.fullName,
                        style: GoogleFonts.sora(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      if (coach.coachingFeePerHour != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          '${coach.coachingFeePerHour} ETB/hr',
                          style: GoogleFonts.inter(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: _amber,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Bio
                if (coach.bio != null && coach.bio!.isNotEmpty)
                  _card(
                    title: 'About',
                    icon: Icons.person_outline,
                    child: Text(
                      coach.bio!,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: AppColors.foreground,
                        height: 1.5,
                      ),
                    ),
                  ),

                if (coach.specialties.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  _card(
                    title: 'Specialties',
                    icon: Icons.star_outline,
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: coach.specialties
                          .map((s) => Chip(
                                label: Text(s, style: const TextStyle(fontSize: 12)),
                                backgroundColor: _navy.withValues(alpha: 0.08),
                                visualDensity: VisualDensity.compact,
                              ))
                          .toList(),
                    ),
                  ),
                ],

                // Schedule
                const SizedBox(height: 12),
                scheduleAsync.when(
                  loading: () => const Padding(
                    padding: EdgeInsets.all(16),
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  error: (_, __) => const SizedBox.shrink(),
                  data: (schedule) {
                    if (schedule.isEmpty) return const SizedBox.shrink();
                    return _card(
                      title: 'Schedule',
                      icon: Icons.calendar_today,
                      child: Column(
                        children: schedule.map((a) {
                          final day = a.dayOfWeek >= 1 && a.dayOfWeek <= 7
                              ? _dayNames[a.dayOfWeek - 1]
                              : 'Day ${a.dayOfWeek}';
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(day,
                                    style: const TextStyle(fontSize: 13, color: AppColors.foreground)),
                                Text(
                                  '${a.startTime} - ${a.endTime}',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: _navy,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),

        // Book button
        if (coach.availableForBooking)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            child: SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: () => context.push('/calendar', extra: {
                  'coachId': coach.id,
                  'coachName': coach.fullName,
                }),
                icon: const Icon(Icons.sports_tennis, size: 20),
                label: Text(
                  'Book with ${coach.fullName.split(' ').first}',
                  style: GoogleFonts.sora(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _amber,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 2,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _card({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: _navy),
              const SizedBox(width: 8),
              Text(
                title,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: _navy,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}
