import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';

import '../../domain/models/booking_models.dart';
import '../../presentation/providers/bookings_provider.dart';

class BookingsScreen extends ConsumerStatefulWidget {
  const BookingsScreen({super.key});

  @override
  ConsumerState<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends ConsumerState<BookingsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'My Bookings',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF1B3A5C),
          ),
        ),
        backgroundColor: AppColors.card,
        elevation: 0,
        automaticallyImplyLeading: false,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.primary,
          indicatorWeight: 3,
          labelColor: const Color(0xFF1B3A5C),
          unselectedLabelColor: AppColors.mutedForeground,
          labelStyle: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
          unselectedLabelStyle: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
          tabs: const [
            Tab(text: 'Upcoming'),
            Tab(text: 'Past'),
            Tab(text: 'Cancelled'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          _BookingsTab(statuses: ['CONFIRMED', 'PENDING_PAYMENT']),
          _BookingsTab(statuses: ['COMPLETED']),
          _BookingsTab(statuses: ['CANCELLED']),
        ],
      ),
    );
  }
}

class _BookingsTab extends ConsumerStatefulWidget {
  final List<String> statuses;

  const _BookingsTab({required this.statuses});

  @override
  ConsumerState<_BookingsTab> createState() => _BookingsTabState();
}

class _BookingsTabState extends ConsumerState<_BookingsTab>
    with AutomaticKeepAliveClientMixin {
  List<BookingResponse> _bookings = [];
  bool _isLoading = true;
  String? _error;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _loadBookings();
  }

  Future<void> _loadBookings() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final service = ref.read(bookingsServiceProvider);
      final List<BookingResponse> all = [];
      for (final status in widget.statuses) {
        final result = await service.listMyBookings(
          status: status,
          page: 1,
          limit: 50,
        );
        all.addAll(result.data);
      }
      // Sort by date descending
      all.sort((a, b) => b.date.compareTo(a.date));
      if (mounted) {
        setState(() {
          _bookings = all;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _error = e.toString();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                size: 48,
                color: AppColors.mutedForeground,
              ),
              const SizedBox(height: 16),
              Text(
                'Failed to load bookings',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.foreground,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.mutedForeground,
                ),
              ),
              const SizedBox(height: 16),
              TextButton(onPressed: _loadBookings, child: const Text('Retry')),
            ],
          ),
        ),
      );
    }

    if (_bookings.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.event_busy,
                size: 64,
                color: AppColors.mutedForeground.withValues(alpha: 0.5),
              ),
              const SizedBox(height: 16),
              Text(
                'No bookings yet',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.foreground,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Your bookings will appear here',
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.mutedForeground.withValues(alpha: 0.8),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: _loadBookings,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _bookings.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) =>
            _BookingCard(booking: _bookings[index]),
      ),
    );
  }
}

class _BookingCard extends StatelessWidget {
  final BookingResponse booking;

  const _BookingCard({required this.booking});

  Color _borderColor() {
    switch (booking.status) {
      case BookingStatus.confirmed:
      case BookingStatus.pendingPayment:
        return AppColors.success;
      case BookingStatus.completed:
        return AppColors.secondary;
      case BookingStatus.cancelled:
        return AppColors.destructive;
      case BookingStatus.noShow:
        return AppColors.warning;
    }
  }

  Color _statusColor() {
    switch (booking.status) {
      case BookingStatus.confirmed:
      case BookingStatus.pendingPayment:
        return AppColors.success;
      case BookingStatus.completed:
        return AppColors.secondary;
      case BookingStatus.cancelled:
        return AppColors.destructive;
      case BookingStatus.noShow:
        return AppColors.warning;
    }
  }

  String _statusLabel() {
    switch (booking.status) {
      case BookingStatus.confirmed:
        return 'Confirmed';
      case BookingStatus.pendingPayment:
        return 'Pending';
      case BookingStatus.completed:
        return 'Completed';
      case BookingStatus.cancelled:
        return 'Cancelled';
      case BookingStatus.noShow:
        return 'No Show';
    }
  }

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('EEE, d MMMM yyyy').format(date);
    } catch (_) {
      return dateStr;
    }
  }

  String _formatTime(String time) {
    try {
      // Handle HH:mm or HH:mm:ss format
      final parts = time.split(':');
      final hour = int.parse(parts[0]);
      final minute = int.parse(parts[1]);
      final dt = DateTime(2000, 1, 1, hour, minute);
      return DateFormat('h:mm a').format(dt);
    } catch (_) {
      return time;
    }
  }

  Widget _buildActionButtons(BuildContext context) {
    switch (booking.status) {
      case BookingStatus.confirmed:
      case BookingStatus.pendingPayment:
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _actionCircle(
              icon: Icons.qr_code,
              color: AppColors.secondary,
              onTap: () => context.push('/bookings/${booking.id}'),
            ),
            const SizedBox(width: 8),
            _actionCircle(
              icon: Icons.close,
              color: AppColors.destructive,
              onTap: () => context.push('/bookings/${booking.id}'),
            ),
          ],
        );
      case BookingStatus.completed:
        return GestureDetector(
          onTap: () => context.push('/bookings/${booking.id}'),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.download, size: 12, color: AppColors.secondary),
              const SizedBox(width: 4),
              Text(
                'Receipt',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.secondary,
                ),
              ),
            ],
          ),
        );
      case BookingStatus.cancelled:
        return Text(
          'Refunded ${booking.finalAmount} ETB',
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.success,
          ),
        );
      case BookingStatus.noShow:
        return const SizedBox.shrink();
    }
  }

  Widget _actionCircle({
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 14, color: color),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final courtDisplay = booking.courtDisplayName != null
        ? '${booking.courtName} - ${booking.courtDisplayName}'
        : booking.courtName;
    final statusColor = _statusColor();

    return GestureDetector(
      onTap: () => context.push('/bookings/${booking.id}'),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: IntrinsicHeight(
          child: Row(
            children: [
              // Left color strip
              Container(
                width: 5,
                decoration: BoxDecoration(
                  color: _borderColor(),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(12),
                    bottomLeft: Radius.circular(12),
                  ),
                ),
              ),
              // Content
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Court name + status badge
                      Row(
                        children: [
                          const Icon(
                            Icons.sports_tennis,
                            size: 15,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              courtDisplay,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF1B3A5C),
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: statusColor.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              _statusLabel(),
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: statusColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      // Date and time
                      Row(
                        children: [
                          const Icon(
                            Icons.calendar_today,
                            size: 13,
                            color: AppColors.mutedForeground,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            _formatDate(booking.date),
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.mutedForeground,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.access_time,
                            size: 13,
                            color: AppColors.mutedForeground,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            '${_formatTime(booking.startTime)} - ${_formatTime(booking.endTime)}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.mutedForeground,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      // Divider + price
                      Container(height: 1, color: AppColors.border),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${booking.finalAmount} ETB',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: booking.status == BookingStatus.completed
                                  ? AppColors.mutedForeground
                                  : AppColors.primary,
                            ),
                          ),
                          _buildActionButtons(context),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
