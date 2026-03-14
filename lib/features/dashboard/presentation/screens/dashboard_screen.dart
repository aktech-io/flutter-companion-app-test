import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/tier_badge.dart';
import '../../../auth/domain/models/auth_models.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../bookings/domain/models/booking_models.dart';
import '../../../bookings/presentation/providers/bookings_provider.dart';
import '../../../profile/data/profile_service.dart';
import '../../../announcements/data/announcements_service.dart';
import '../../../announcements/domain/models/announcement_models.dart';
import '../../../credits/presentation/providers/credits_provider.dart';

// ---------------------------------------------------------------------------
// Providers
// ---------------------------------------------------------------------------

final _userStatsProvider = FutureProvider<UserStatsResponse>((ref) async {
  return ProfileService().getUserStats();
});

final _publicAnnouncementsProvider =
    FutureProvider<List<AnnouncementResponse>>((ref) async {
  final result = await AnnouncementsService().listPublic(limit: 5);
  return result.data;
});

final _upcomingBookingProvider =
    FutureProvider<BookingResponse?>((ref) async {
  final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
  final service = ref.read(bookingsServiceProvider);
  final result = await service.listMyBookings(
    date: today,
    status: 'CONFIRMED',
    limit: 10,
  );

  final now = DateTime.now();
  // Find the first booking that hasn't ended yet
  for (final b in result.data) {
    final endParts = b.endTime.split(':');
    final endHour = int.tryParse(endParts[0]) ?? 0;
    final endMin = endParts.length > 1 ? (int.tryParse(endParts[1]) ?? 0) : 0;
    final bookingDate = DateTime.tryParse(b.date) ?? now;
    final endDt = DateTime(
      bookingDate.year,
      bookingDate.month,
      bookingDate.day,
      endHour,
      endMin,
    );
    if (endDt.isAfter(now)) return b;
  }
  return null;
});

// ---------------------------------------------------------------------------
// Colors
// ---------------------------------------------------------------------------

const _navy = Color(0xFF1B3A5C);
const _amber = Color(0xFFE8A020);
const _skyBlue = Color(0xFF2E75B6);

// ---------------------------------------------------------------------------
// Dashboard Screen
// ---------------------------------------------------------------------------

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final user = authState.user;
    final firstName = _extractFirstName(user?.fullName ?? 'Pilot');
    final greeting = _timeGreeting();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        color: _amber,
        onRefresh: () async {
          ref.invalidate(_upcomingBookingProvider);
          ref.invalidate(_userStatsProvider);
          ref.invalidate(_publicAnnouncementsProvider);
          ref.invalidate(walletBalanceProvider);
        },
        child: CustomScrollView(
          slivers: [
            // ── Header gradient ──
            SliverToBoxAdapter(
              child: _HeaderSection(
                greeting: greeting,
                firstName: firstName,
                initials: _initials(user?.fullName ?? 'P'),
                memberTier: user?.memberTier,
                onNotificationTap: () => context.push('/account/notifications'),
              ),
            ),

            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  const SizedBox(height: 4),

                  // ── Wallet Balance ──
                  _WalletBalanceCard(ref: ref),

                  const SizedBox(height: 12),

                  // ── Upcoming booking ──
                  _UpcomingBookingCard(ref: ref),

                  const SizedBox(height: 16),

                  // ── Quick Book CTA ──
                  _QuickBookButton(onTap: () => context.push('/calendar')),

                  const SizedBox(height: 20),

                  // ── Stats row ──
                  _StatsRow(ref: ref),

                  const SizedBox(height: 20),

                  // ── Club News ──
                  _ClubNewsSection(ref: ref),

                  const SizedBox(height: 24),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _timeGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  String _extractFirstName(String fullName) {
    final parts = fullName.trim().split(' ');
    return parts.first;
  }

  String _initials(String fullName) {
    final parts = fullName.trim().split(' ').where((s) => s.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }
}

// ---------------------------------------------------------------------------
// Header
// ---------------------------------------------------------------------------

class _HeaderSection extends StatelessWidget {
  final String greeting;
  final String firstName;
  final String initials;
  final MemberTier? memberTier;
  final VoidCallback onNotificationTap;

  const _HeaderSection({
    required this.greeting,
    required this.firstName,
    required this.initials,
    this.memberTier,
    required this.onNotificationTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_navy, Color(0xFF142D4A)],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          child: Row(
            children: [
              // Avatar
              CircleAvatar(
                radius: 22,
                backgroundColor: _amber,
                child: Text(
                  initials,
                  style: GoogleFonts.sora(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: _navy,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              // Greeting
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$greeting,',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Capt. $firstName',
                      style: GoogleFonts.sora(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    if (memberTier != null) ...[
                      const SizedBox(height: 4),
                      TierBadge(tier: memberTier!, fontSize: 10),
                    ],
                  ],
                ),
              ),
              // Notification bell
              GestureDetector(
                onTap: onNotificationTap,
                child: Stack(
                  children: [
                    const Icon(Icons.notifications_outlined,
                        color: Colors.white, size: 26),
                    Positioned(
                      top: 0,
                      right: 0,
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: _amber,
                          shape: BoxShape.circle,
                          border: Border.all(color: _navy, width: 1.5),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Wallet Balance Card
// ---------------------------------------------------------------------------

class _WalletBalanceCard extends StatelessWidget {
  final WidgetRef ref;

  const _WalletBalanceCard({required this.ref});

  @override
  Widget build(BuildContext context) {
    final walletAsync = ref.watch(walletBalanceProvider);

    return walletAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
      data: (wallet) {
        return GestureDetector(
          onTap: () => context.push('/account/credit-history'),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [_navy, Color(0xFF2A5080)],
              ),
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: _amber.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.account_balance_wallet,
                    color: _amber,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Wallet Balance',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: Colors.white60,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'ETB ${wallet.balance}',
                        style: GoogleFonts.sora(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: _amber,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  'View History',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: Colors.white60,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(
                  Icons.chevron_right,
                  size: 16,
                  color: Colors.white60,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Upcoming Booking Card
// ---------------------------------------------------------------------------

class _UpcomingBookingCard extends StatelessWidget {
  final WidgetRef ref;

  const _UpcomingBookingCard({required this.ref});

  @override
  Widget build(BuildContext context) {
    final asyncBooking = ref.watch(_upcomingBookingProvider);

    return asyncBooking.when(
      loading: () => _cardShell(
        child: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2, color: _amber),
            ),
          ),
        ),
      ),
      error: (_, __) => const SizedBox.shrink(),
      data: (booking) {
        if (booking == null) {
          return _cardShell(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Icon(Icons.sports_tennis,
                      size: 36, color: _navy.withValues(alpha: 0.3)),
                  const SizedBox(height: 8),
                  Text(
                    'No upcoming bookings',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: AppColors.mutedForeground,
                    ),
                  ),
                ],
              ),
            ),
          );
        }
        return _buildBookingCard(context, booking);
      },
    );
  }

  Widget _cardShell({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
        border: const Border(left: BorderSide(color: _amber, width: 4)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildBookingCard(BuildContext context, BookingResponse booking) {
    final now = DateTime.now();
    final bookingDate = DateTime.tryParse(booking.date) ?? now;
    final startParts = booking.startTime.split(':');
    final startHour = int.tryParse(startParts[0]) ?? 0;
    final startMin =
        startParts.length > 1 ? (int.tryParse(startParts[1]) ?? 0) : 0;
    final startDt = DateTime(
      bookingDate.year,
      bookingDate.month,
      bookingDate.day,
      startHour,
      startMin,
    );
    final diff = startDt.difference(now);
    final startsIn = _formatDuration(diff);

    final dateStr = DateFormat('EEEE, d MMMM').format(bookingDate);
    final timeStr =
        '${_formatTime(booking.startTime)} - ${_formatTime(booking.endTime)}';

    return _cardShell(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Label
            Text(
              'YOUR NEXT BOOKING',
              style: GoogleFonts.inter(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.5,
                color: AppColors.mutedForeground,
              ),
            ),
            const SizedBox(height: 10),
            // Court name
            Row(
              children: [
                Icon(Icons.airplanemode_active,
                    size: 18, color: _amber),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    booking.courtDisplayName ?? booking.courtName,
                    style: GoogleFonts.sora(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: _navy,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            // Date & time
            Row(
              children: [
                Icon(Icons.calendar_today,
                    size: 14, color: AppColors.mutedForeground),
                const SizedBox(width: 6),
                Text(
                  dateStr,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: AppColors.mutedForeground,
                  ),
                ),
                const SizedBox(width: 16),
                Icon(Icons.access_time,
                    size: 14, color: AppColors.mutedForeground),
                const SizedBox(width: 6),
                Text(
                  timeStr,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: AppColors.mutedForeground,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Status badge + "starts in" counter
            Row(
              children: [
                if (diff.isNegative)
                  _statusChip('In Progress', AppColors.success)
                else
                  _statusChip(
                    'Starts in $startsIn',
                    _amber,
                  ),
                const Spacer(),
                _statusChip(
                  _statusLabel(booking.status),
                  _statusColor(booking.status),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: GoogleFonts.sora(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  String _formatDuration(Duration d) {
    if (d.isNegative) return '0m';
    final hours = d.inHours;
    final mins = d.inMinutes.remainder(60);
    if (hours > 0 && mins > 0) return '${hours}h ${mins}m';
    if (hours > 0) return '${hours}h';
    return '${mins}m';
  }

  String _formatTime(String time) {
    final parts = time.split(':');
    final hour = int.tryParse(parts[0]) ?? 0;
    final min = parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0;
    final period = hour >= 12 ? 'PM' : 'AM';
    final h = hour == 0
        ? 12
        : hour > 12
            ? hour - 12
            : hour;
    return '$h:${min.toString().padLeft(2, '0')} $period';
  }

  String _statusLabel(BookingStatus s) {
    switch (s) {
      case BookingStatus.confirmed:
        return 'Confirmed';
      case BookingStatus.pendingPayment:
        return 'Pending';
      case BookingStatus.cancelled:
        return 'Cancelled';
      case BookingStatus.completed:
        return 'Completed';
      case BookingStatus.noShow:
        return 'No Show';
    }
  }

  Color _statusColor(BookingStatus s) {
    switch (s) {
      case BookingStatus.confirmed:
        return AppColors.success;
      case BookingStatus.pendingPayment:
        return _amber;
      case BookingStatus.cancelled:
        return AppColors.destructive;
      case BookingStatus.completed:
        return _skyBlue;
      case BookingStatus.noShow:
        return AppColors.warning;
    }
  }
}

// ---------------------------------------------------------------------------
// Quick Book Button
// ---------------------------------------------------------------------------

class _QuickBookButton extends StatelessWidget {
  final VoidCallback onTap;

  const _QuickBookButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton.icon(
        onPressed: onTap,
        icon: const Icon(Icons.sports_tennis, size: 20),
        label: Text(
          'Quick Book',
          style: GoogleFonts.sora(
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: _amber,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          elevation: 2,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Stats Row
// ---------------------------------------------------------------------------

class _StatsRow extends StatelessWidget {
  final WidgetRef ref;

  const _StatsRow({required this.ref});

  @override
  Widget build(BuildContext context) {
    final asyncStats = ref.watch(_userStatsProvider);

    return asyncStats.when(
      loading: () => Row(
        children: List.generate(
          3,
          (idx) => Expanded(
            child: Container(
              margin: EdgeInsets.only(
                left: idx == 0 ? 0 : 6,
                right: idx == 2 ? 0 : 6,
              ),
              height: 100,
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child:
                      CircularProgressIndicator(strokeWidth: 2, color: _navy),
                ),
              ),
            ),
          ),
        ),
      ),
      error: (e, _) => Center(
        child: Text(
          'Could not load stats',
          style: GoogleFonts.inter(
              fontSize: 13, color: AppColors.mutedForeground),
        ),
      ),
      data: (stats) {
        final items = [
          _StatItem(
            icon: Icons.sports_tennis,
            value: '${stats.totalBookings}',
            label: 'Sessions',
          ),
          _StatItem(
            icon: Icons.timer_outlined,
            value: '${stats.totalBookings}h',
            label: 'Played',
          ),
          _StatItem(
            icon: Icons.account_balance_wallet_outlined,
            value: _formatETB(stats.totalSpent),
            label: 'ETB Spent',
          ),
        ];

        return Row(
          children: items.asMap().entries.map((entry) {
            final i = entry.key;
            final item = entry.value;
            return Expanded(
              child: Container(
                margin: EdgeInsets.only(
                  left: i == 0 ? 0 : 6,
                  right: i == 2 ? 0 : 6,
                ),
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(14),
                  border: const Border(
                    top: BorderSide(color: _navy, width: 3),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(item.icon, size: 22, color: _navy),
                    const SizedBox(height: 6),
                    Text(
                      item.value,
                      style: GoogleFonts.sora(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: _navy,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.label,
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        color: AppColors.mutedForeground,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  String _formatETB(String amount) {
    final value = double.tryParse(amount) ?? 0;
    if (value >= 1000) {
      final formatted = NumberFormat('#,##0', 'en_US').format(value);
      return formatted;
    }
    return amount;
  }
}

class _StatItem {
  final IconData icon;
  final String value;
  final String label;

  const _StatItem({
    required this.icon,
    required this.value,
    required this.label,
  });
}

// ---------------------------------------------------------------------------
// Club News Section
// ---------------------------------------------------------------------------

class _ClubNewsSection extends StatelessWidget {
  final WidgetRef ref;

  const _ClubNewsSection({required this.ref});

  @override
  Widget build(BuildContext context) {
    final asyncAnnouncements = ref.watch(_publicAnnouncementsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Club News',
          style: GoogleFonts.sora(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: _navy,
          ),
        ),
        const SizedBox(height: 12),
        asyncAnnouncements.when(
          loading: () => Container(
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Center(
              child: SizedBox(
                width: 20,
                height: 20,
                child:
                    CircularProgressIndicator(strokeWidth: 2, color: _amber),
              ),
            ),
          ),
          error: (_, __) => Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Center(
              child: Text(
                'Could not load news',
                style: GoogleFonts.inter(
                    fontSize: 13, color: AppColors.mutedForeground),
              ),
            ),
          ),
          data: (announcements) {
            if (announcements.isEmpty) {
              return Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Center(
                  child: Text(
                    'No announcements yet',
                    style: GoogleFonts.inter(
                        fontSize: 13, color: AppColors.mutedForeground),
                  ),
                ),
              );
            }

            return Column(
              children: announcements.map((a) => _newsCard(a)).toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _newsCard(AnnouncementResponse announcement) {
    final dateStr = _formatAnnouncementDate(
      announcement.sentAt ?? announcement.createdAt,
    );

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
        border: const Border(top: BorderSide(color: _amber, width: 3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              announcement.title,
              style: GoogleFonts.sora(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: _navy,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              announcement.body,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.inter(
                fontSize: 13,
                color: AppColors.mutedForeground,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              dateStr,
              style: GoogleFonts.inter(
                fontSize: 11,
                color: AppColors.mutedForeground,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatAnnouncementDate(String isoDate) {
    final dt = DateTime.tryParse(isoDate);
    if (dt == null) return isoDate;
    return DateFormat('MMM d, yyyy').format(dt);
  }
}
