import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../../../core/widgets/error_view.dart';
import '../../domain/models/coach_models.dart';
import '../providers/coaches_provider.dart';

class CoachSessionsScreen extends ConsumerWidget {
  const CoachSessionsScreen({super.key});

  static const _navy = Color(0xFF1B3A5C);
  static const _amber = Color(0xFFE8A020);
  static const _green = Color(0xFF16A34A);
  static const _red = Color(0xFFDC2626);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessionsAsync = ref.watch(pendingSessionsProvider);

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
          'My Sessions',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: _navy,
          ),
        ),
      ),
      body: sessionsAsync.when(
        loading: () => const LoadingIndicator(message: 'Loading sessions...'),
        error: (e, _) => ErrorView(
          message: e.toString(),
          onRetry: () => ref.invalidate(pendingSessionsProvider),
        ),
        data: (sessions) => sessions.isEmpty
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.event_available, size: 48, color: _navy.withValues(alpha: 0.3)),
                    const SizedBox(height: 12),
                    Text(
                      'No pending sessions',
                      style: GoogleFonts.inter(fontSize: 16, color: AppColors.mutedForeground),
                    ),
                  ],
                ),
              )
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: sessions.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (_, i) => _sessionCard(context, ref, sessions[i]),
              ),
      ),
    );
  }

  Widget _sessionCard(BuildContext context, WidgetRef ref, CoachSession session) {
    String dateStr;
    try {
      final dt = DateTime.parse(session.date);
      dateStr = DateFormat('EEE, d MMM yyyy').format(dt);
    } catch (_) {
      dateStr = session.date;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
        border: const Border(left: BorderSide(color: _amber, width: 4)),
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
              Expanded(
                child: Text(
                  session.bookerName ?? 'Unknown',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: _navy,
                  ),
                ),
              ),
              if (session.bookingRef != null)
                Text(
                  session.bookingRef!,
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 11,
                    color: AppColors.mutedForeground,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.sports_tennis, size: 14, color: AppColors.mutedForeground),
              const SizedBox(width: 6),
              Text(
                session.courtName ?? 'Court',
                style: GoogleFonts.inter(fontSize: 13, color: AppColors.mutedForeground),
              ),
              const SizedBox(width: 16),
              Icon(Icons.calendar_today, size: 14, color: AppColors.mutedForeground),
              const SizedBox(width: 6),
              Text(
                dateStr,
                style: GoogleFonts.inter(fontSize: 13, color: AppColors.mutedForeground),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(Icons.access_time, size: 14, color: AppColors.mutedForeground),
              const SizedBox(width: 6),
              Text(
                '${session.startTime} - ${session.endTime} (${session.durationHours}hr)',
                style: GoogleFonts.inter(fontSize: 13, color: AppColors.mutedForeground),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _handleDecline(context, ref, session),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _red,
                    side: const BorderSide(color: _red),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text('Decline'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => _handleAccept(context, ref, session),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _green,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text('Accept'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _handleAccept(BuildContext context, WidgetRef ref, CoachSession session) async {
    try {
      await ref.read(coachesServiceProvider).acceptSession(session.bookingId);
      ref.invalidate(pendingSessionsProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Session accepted'), backgroundColor: _green),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed: $e'), backgroundColor: _red),
        );
      }
    }
  }

  Future<void> _handleDecline(BuildContext context, WidgetRef ref, CoachSession session) async {
    try {
      await ref.read(coachesServiceProvider).declineSession(session.bookingId);
      ref.invalidate(pendingSessionsProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Session declined'), backgroundColor: _amber),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed: $e'), backgroundColor: _red),
        );
      }
    }
  }
}
