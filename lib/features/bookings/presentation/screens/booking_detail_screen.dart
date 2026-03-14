import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/tier_badge.dart';
import '../../domain/models/booking_models.dart';
import '../../presentation/providers/bookings_provider.dart';
import '../../../credits/presentation/providers/credits_provider.dart';

class BookingDetailScreen extends ConsumerWidget {
  final String bookingId;

  const BookingDetailScreen({super.key, required this.bookingId});

  static const _navy = Color(0xFF1B3A5C);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookingAsync = ref.watch(bookingDetailProvider(bookingId));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: _navy),
          onPressed: () => context.pop(),
        ),
        title: Text(
          'Booking Details',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: _navy,
          ),
        ),
        backgroundColor: AppColors.card,
        elevation: 0,
      ),
      body: bookingAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
        error: (error, _) => Center(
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
                  'Failed to load booking',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.foreground,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  error.toString(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.mutedForeground,
                  ),
                ),
                const SizedBox(height: 16),
                TextButton(
                  onPressed: () =>
                      ref.invalidate(bookingDetailProvider(bookingId)),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
        data: (booking) =>
            _BookingDetailBody(booking: booking, bookingId: bookingId),
      ),
    );
  }
}

class _BookingDetailBody extends ConsumerStatefulWidget {
  final BookingDetailResponse booking;
  final String bookingId;

  const _BookingDetailBody({required this.booking, required this.bookingId});

  @override
  ConsumerState<_BookingDetailBody> createState() => _BookingDetailBodyState();
}

class _BookingDetailBodyState extends ConsumerState<_BookingDetailBody> {
  bool _isCancelling = false;

  static const _navy = Color(0xFF1B3A5C);
  static const _amber = Color(0xFFE8A020);
  static const _green = Color(0xFF16A34A);
  static const _red = Color(0xFFDC2626);

  Color _statusBannerColor(BookingStatus status) {
    switch (status) {
      case BookingStatus.confirmed:
        return _green;
      case BookingStatus.pendingPayment:
        return _amber;
      case BookingStatus.cancelled:
        return _red;
      case BookingStatus.completed:
        return AppColors.secondary;
      case BookingStatus.noShow:
        return AppColors.warning;
    }
  }

  IconData _statusIcon(BookingStatus status) {
    switch (status) {
      case BookingStatus.confirmed:
        return Icons.check_circle;
      case BookingStatus.pendingPayment:
        return Icons.schedule;
      case BookingStatus.cancelled:
        return Icons.cancel;
      case BookingStatus.completed:
        return Icons.task_alt;
      case BookingStatus.noShow:
        return Icons.person_off;
    }
  }

  String _statusLabel(BookingStatus status) {
    switch (status) {
      case BookingStatus.confirmed:
        return 'Confirmed';
      case BookingStatus.pendingPayment:
        return 'Pending Payment';
      case BookingStatus.cancelled:
        return 'Cancelled';
      case BookingStatus.completed:
        return 'Completed';
      case BookingStatus.noShow:
        return 'No Show';
    }
  }

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('EEEE, d MMMM yyyy').format(date);
    } catch (_) {
      return dateStr;
    }
  }

  String _formatTime(String time) {
    try {
      final parts = time.split(':');
      final hour = int.parse(parts[0]);
      final minute = int.parse(parts[1]);
      final dt = DateTime(2000, 1, 1, hour, minute);
      return DateFormat('h:mm a').format(dt);
    } catch (_) {
      return time;
    }
  }

  String _formatDateTime(String dateTimeStr) {
    try {
      final dt = DateTime.parse(dateTimeStr);
      return DateFormat('d MMM yyyy, h:mm a').format(dt);
    } catch (_) {
      return dateTimeStr;
    }
  }

  String _refundInfo() {
    final booking = widget.booking;
    final amount = double.tryParse(booking.finalAmount) ?? 0;

    try {
      final bookingDate = DateTime.parse(booking.date);
      final timeParts = booking.startTime.split(':');
      final startHour = int.parse(timeParts[0]);
      final startMin = timeParts.length > 1 ? int.parse(timeParts[1]) : 0;
      final startDt = DateTime(
        bookingDate.year,
        bookingDate.month,
        bookingDate.day,
        startHour,
        startMin,
      );
      final hoursUntil = startDt.difference(DateTime.now()).inHours;

      if (hoursUntil >= 24) {
        return 'You\'ll receive ETB ${amount.toStringAsFixed(2)} in booking credits (100% refund).';
      } else if (hoursUntil >= 6) {
        final refund = amount * 0.5;
        return 'You\'ll receive ETB ${refund.toStringAsFixed(2)} in booking credits (50% refund).';
      } else {
        return 'No refund — cancellation is within 6 hours of start time.';
      }
    } catch (_) {
      return 'Refund will be added to your booking credits if eligible.';
    }
  }

  Future<void> _cancelBooking() async {
    final refundText = _refundInfo();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Cancel Booking',
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w700,
            color: _navy,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Are you sure you want to cancel this booking? This action cannot be undone.',
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: _amber.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.monetization_on,
                      size: 16, color: _amber),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      refundText,
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              'Keep Booking',
              style: TextStyle(color: AppColors.mutedForeground),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: _red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text('Cancel Booking'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _isCancelling = true);

    try {
      final service = ref.read(bookingsServiceProvider);
      await service.cancelBooking(widget.bookingId);
      if (mounted) {
        ref.invalidate(bookingDetailProvider(widget.bookingId));
        ref.invalidate(creditBalanceProvider);

        // Determine refund message
        final booking = widget.booking;
        final amount = double.tryParse(booking.finalAmount) ?? 0;
        String msg = 'Booking cancelled successfully';
        try {
          final bookingDate = DateTime.parse(booking.date);
          final timeParts = booking.startTime.split(':');
          final startHour = int.parse(timeParts[0]);
          final startMin =
              timeParts.length > 1 ? int.parse(timeParts[1]) : 0;
          final startDt = DateTime(
            bookingDate.year,
            bookingDate.month,
            bookingDate.day,
            startHour,
            startMin,
          );
          final hoursUntil = startDt.difference(DateTime.now()).inHours;
          if (hoursUntil >= 24) {
            msg =
                'ETB ${amount.toStringAsFixed(2)} added to your booking credits';
          } else if (hoursUntil >= 6) {
            final refund = amount * 0.5;
            msg =
                'ETB ${refund.toStringAsFixed(2)} added to your booking credits';
          }
        } catch (_) {}

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(msg),
            backgroundColor: _green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to cancel: $e'),
            backgroundColor: _red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isCancelling = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final booking = widget.booking;
    final statusColor = _statusBannerColor(booking.status);
    final courtDisplay = booking.courtDisplayName != null
        ? '${booking.courtName} - ${booking.courtDisplayName}'
        : booking.courtName;
    final qrData = booking.qrCodeToken ?? booking.bookingRef;

    return Column(
      children: [
        // Status banner
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          color: statusColor,
          child: Row(
            children: [
              Icon(_statusIcon(booking.status), color: Colors.white, size: 18),
              const SizedBox(width: 8),
              Text(
                _statusLabel(booking.status),
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
        // Scrollable content
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Court info card (gradient)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [_navy, Color(0xFF2A5080)],
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.sports_tennis,
                            size: 18,
                            color: _amber,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              courtDisplay,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      _iconRow(
                        Icons.calendar_today,
                        _formatDate(booking.date),
                        Colors.white70,
                      ),
                      const SizedBox(height: 6),
                      _iconRow(
                        Icons.access_time,
                        '${_formatTime(booking.startTime)} - ${_formatTime(booking.endTime)}',
                        Colors.white70,
                      ),
                      const SizedBox(height: 6),
                      _iconRow(
                        Icons.timer_outlined,
                        '${booking.durationHours} hour${booking.durationHours > 1 ? 's' : ''}',
                        Colors.white70,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Booking reference card
                _detailCard(
                  title: 'Booking Reference',
                  icon: Icons.confirmation_number_outlined,
                  children: [
                    _detailRow('Ref', booking.bookingRef),
                    if (booking.userFullName != null)
                      _detailRow('Booked by', booking.userFullName!),
                    if (booking.guestCount > 0)
                      _detailRow('Guests', booking.guestNames.join(', ')),
                  ],
                ),
                // Players card (V2)
                if (booking.players.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  _detailCard(
                    title: 'Players',
                    icon: Icons.people,
                    children: booking.players.map((p) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            Expanded(
                              child: Row(
                                children: [
                                  Text(
                                    p.displayName,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 13,
                                      fontWeight: p.isBooker ? FontWeight.w700 : FontWeight.w500,
                                      color: AppColors.foreground,
                                    ),
                                  ),
                                  if (p.isBooker) ...[
                                    const SizedBox(width: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                                      decoration: BoxDecoration(
                                        color: _amber.withValues(alpha: 0.15),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: const Text('Booker',
                                          style: TextStyle(fontSize: 9, fontWeight: FontWeight.w600, color: _amber)),
                                    ),
                                  ],
                                  if (p.memberTier != null) ...[
                                    const SizedBox(width: 6),
                                    TierBadge(tier: p.memberTier!, fontSize: 9),
                                  ],
                                ],
                              ),
                            ),
                            if (p.amountCharged != null)
                              Text(
                                '${p.amountCharged} ETB',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: _amber,
                                ),
                              ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ] else if (booking.guestCount > 0) ...[
                  // Fallback for V1 bookings
                ],

                // Coaching fee
                if (booking.coachName != null) ...[
                  const SizedBox(height: 16),
                  _detailCard(
                    title: 'Coaching',
                    icon: Icons.sports,
                    children: [
                      _detailRow('Coach', booking.coachName!),
                      if (booking.coachingFee != null)
                        _detailRow('Coaching Fee', '${booking.coachingFee} ETB',
                            valueColor: _amber, valueBold: true),
                    ],
                  ),
                ],

                const SizedBox(height: 16),

                // Payment details card
                _detailCard(
                  title: 'Payment Details',
                  icon: Icons.payment,
                  iconBgColor: AppColors.telebirr,
                  children: [
                    _detailRow('Method', 'Telebirr'),
                    _detailRow(
                      'Amount Paid',
                      '${booking.paymentAmount ?? booking.finalAmount} ETB',
                      valueColor: _amber,
                      valueBold: true,
                    ),
                    if (booking.telebirrRef != null)
                      _detailRow(
                        'Reference',
                        booking.telebirrRef!,
                        valueStyle: GoogleFonts.jetBrainsMono(
                          fontSize: 13,
                          color: AppColors.secondary,
                        ),
                      ),
                    _detailRow(
                      'Payment Date',
                      _formatDateTime(booking.createdAt),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // QR Code section
                if (booking.status == BookingStatus.confirmed ||
                    booking.status == BookingStatus.pendingPayment)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Text(
                          'Entry Pass',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: _navy,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: _navy.withValues(alpha: 0.15),
                              width: 2,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: QrImageView(
                            data: qrData,
                            version: QrVersions.auto,
                            size: 160,
                            eyeStyle: QrEyeStyle(
                              eyeShape: QrEyeShape.square,
                              color: _navy,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Show this at the court entrance',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.mutedForeground,
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 16),

                // Cancel button
                if (booking.status == BookingStatus.confirmed ||
                    booking.status == BookingStatus.pendingPayment)
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _isCancelling ? null : _cancelBooking,
                      icon: _isCancelling
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: _red,
                              ),
                            )
                          : const Icon(Icons.cancel_outlined),
                      label: Text(
                        _isCancelling ? 'Cancelling...' : 'Cancel Booking',
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _red,
                        side: const BorderSide(color: _red, width: 1.5),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        textStyle: GoogleFonts.plusJakartaSans(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _iconRow(IconData icon, String text, Color color) {
    return Row(
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 8),
        Text(text, style: TextStyle(fontSize: 14, color: color)),
      ],
    );
  }

  Widget _detailCard({
    required String title,
    required IconData icon,
    Color? iconBgColor,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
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
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: (iconBgColor ?? _navy).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 16, color: iconBgColor ?? _navy),
              ),
              const SizedBox(width: 10),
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
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );
  }

  Widget _detailRow(
    String label,
    String value, {
    Color? valueColor,
    bool valueBold = false,
    TextStyle? valueStyle,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.mutedForeground,
            ),
          ),
          const SizedBox(width: 16),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style:
                  valueStyle ??
                  GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: valueBold ? FontWeight.w700 : FontWeight.w500,
                    color: valueColor ?? AppColors.foreground,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
