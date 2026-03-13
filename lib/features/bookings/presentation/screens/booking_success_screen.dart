import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:confetti/confetti.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../../core/theme/app_colors.dart';
import '../../data/bookings_service.dart';
import '../../domain/models/booking_models.dart';

const _kNavy = Color(0xFF1B3A5C);
const _kAmber = Color(0xFFE8A020);
const _kGreen = Color(0xFF16A34A);

class BookingSuccessScreen extends ConsumerStatefulWidget {
  const BookingSuccessScreen({super.key});

  @override
  ConsumerState<BookingSuccessScreen> createState() =>
      _BookingSuccessScreenState();
}

class _BookingSuccessScreenState extends ConsumerState<BookingSuccessScreen>
    with SingleTickerProviderStateMixin {
  late ConfettiController _confettiController;
  late AnimationController _checkController;
  late Animation<double> _checkScale;

  String _bookingId = '';
  BookingDetailResponse? _booking;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();

    _confettiController =
        ConfettiController(duration: const Duration(seconds: 2));

    _checkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _checkScale = CurvedAnimation(
      parent: _checkController,
      curve: Curves.elasticOut,
    );

    // Fire confetti + checkmark animation after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _confettiController.play();
      _checkController.forward();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final extra = GoRouterState.of(context).extra as Map<String, dynamic>?;
    final id = extra?['bookingId'] as String? ?? '';
    if (id.isNotEmpty && id != _bookingId) {
      _bookingId = id;
      _fetchBooking();
    }
  }

  Future<void> _fetchBooking() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final detail = await BookingsService().getBooking(_bookingId);
      if (mounted) {
        setState(() {
          _booking = detail;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _checkController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.card,
      body: Stack(
        children: [
          // Confetti
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              colors: const [_kGreen, _kAmber, _kNavy, Colors.white],
              numberOfParticles: 30,
              maxBlastForce: 20,
              minBlastForce: 5,
              gravity: 0.3,
            ),
          ),

          // Content
          SafeArea(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: _kAmber))
                : _error != null
                    ? _buildError()
                    : _buildSuccess(),
          ),
        ],
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline,
                size: 48, color: AppColors.destructive),
            const SizedBox(height: 12),
            const Text(
              'Could not load booking details',
              style: TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w600, color: _kNavy),
            ),
            const SizedBox(height: 8),
            Text(_error ?? '',
                style: const TextStyle(
                    fontSize: 12, color: AppColors.mutedForeground),
                textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _fetchBooking,
              style: ElevatedButton.styleFrom(
                  backgroundColor: _kAmber, foregroundColor: Colors.white),
              child: const Text('Retry'),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => context.go('/home'),
              child: const Text('Back to Home',
                  style: TextStyle(color: _kNavy)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSuccess() {
    final booking = _booking!;
    final qrData = booking.qrCodeToken ?? booking.bookingRef;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          const SizedBox(height: 60),

          // ── Checkmark ──────────────────────────────
          ScaleTransition(
            scale: _checkScale,
            child: Container(
              width: 96,
              height: 96,
              decoration: const BoxDecoration(
                color: _kGreen,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check,
                size: 48,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 24),

          // ── Title ──────────────────────────────────
          const Text(
            'Booking Confirmed!',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: _kNavy,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Payment received  ·  Ref: ${booking.bookingRef}',
            style: const TextStyle(
              fontSize: 13,
              fontFamily: 'monospace',
              color: AppColors.mutedForeground,
            ),
          ),
          const SizedBox(height: 24),

          // ── Booking Summary Card ───────────────────
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
              border: const Border(
                left: BorderSide(color: _kGreen, width: 4),
              ),
            ),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.flight, size: 16, color: _kAmber),
                    const SizedBox(width: 8),
                    Text(
                      '${booking.courtDisplayName ?? booking.courtName} Court',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: _kNavy,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  booking.date,
                  style: const TextStyle(
                      fontSize: 14, color: AppColors.foreground),
                ),
                Text(
                  '${booking.startTime} – ${booking.endTime}',
                  style: const TextStyle(
                      fontSize: 14, color: AppColors.foreground),
                ),
                const SizedBox(height: 6),
                Text(
                  '${booking.finalAmount} ETB via Telebirr',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: _kGreen,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // ── QR Code ────────────────────────────────
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _kNavy.withValues(alpha: 0.15),
                width: 2,
              ),
            ),
            child: QrImageView(
              data: qrData,
              version: QrVersions.auto,
              size: 160,
              eyeStyle: const QrEyeStyle(
                eyeShape: QrEyeShape.square,
                color: _kNavy,
              ),
              dataModuleStyle: const QrDataModuleStyle(
                dataModuleShape: QrDataModuleShape.square,
                color: _kNavy,
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Show this at the court entrance',
            style:
                TextStyle(fontSize: 12, color: AppColors.mutedForeground),
          ),
          const SizedBox(height: 32),

          // ── Action Buttons ─────────────────────────
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    // Placeholder for receipt download
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Receipt download coming soon')),
                    );
                  },
                  icon: const Icon(Icons.download, size: 16),
                  label: const Text('Receipt'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _kNavy,
                    side: const BorderSide(color: _kNavy),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    // Placeholder for calendar add
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Calendar sync coming soon')),
                    );
                  },
                  icon: const Icon(Icons.calendar_month, size: 16),
                  label: const Text('Calendar'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.mutedForeground,
                    side: const BorderSide(color: AppColors.mutedForeground),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // View Booking
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => context.go('/bookings/${booking.id}'),
              style: OutlinedButton.styleFrom(
                foregroundColor: _kNavy,
                side: const BorderSide(color: _kNavy),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: const Text(
                'View Booking',
                style: TextStyle(
                    fontSize: 15, fontWeight: FontWeight.w600),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Back to Home
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: () => context.go('/home'),
              style: ElevatedButton.styleFrom(
                backgroundColor: _kAmber,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 2,
              ),
              child: const Text(
                'Back to Home',
                style: TextStyle(
                    fontSize: 15, fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}
