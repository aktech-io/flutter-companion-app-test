import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../data/payments_service.dart';

const _kNavy = Color(0xFF1B3A5C);
const _kAmber = Color(0xFFE8A020);

class PaymentProcessingScreen extends ConsumerStatefulWidget {
  const PaymentProcessingScreen({super.key});

  @override
  ConsumerState<PaymentProcessingScreen> createState() =>
      _PaymentProcessingScreenState();
}

class _PaymentProcessingScreenState
    extends ConsumerState<PaymentProcessingScreen>
    with TickerProviderStateMixin {
  late String _bookingId;
  late String _paymentRef;
  int _secondsRemaining = 60;
  Timer? _countdownTimer;
  Timer? _pollTimer;
  bool _hasNavigated = false;
  String? _errorMessage;

  // Pulse animation
  late AnimationController _pulseController;

  // Dots animation
  late AnimationController _dotsController;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final extra = GoRouterState.of(context).extra as Map<String, dynamic>?;
    _bookingId = extra?['bookingId'] as String? ?? '';
    _paymentRef = extra?['paymentRef'] as String? ?? '';
  }

  @override
  void initState() {
    super.initState();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();

    _dotsController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();

    // Start countdown
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        _secondsRemaining = (_secondsRemaining - 1).clamp(0, 300);
      });
      if (_secondsRemaining <= 0) {
        timer.cancel();
        if (!_hasNavigated && mounted) {
          setState(() => _errorMessage = 'Payment timed out');
        }
      }
    });

    // Poll payment status every 3 seconds
    _pollTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (!mounted || _hasNavigated) {
        timer.cancel();
        return;
      }
      _checkPaymentStatus();
    });
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _pollTimer?.cancel();
    _pulseController.dispose();
    _dotsController.dispose();
    super.dispose();
  }

  Future<void> _checkPaymentStatus() async {
    if (_paymentRef.isEmpty) return;
    try {
      final payment =
          await PaymentsService().getPaymentStatus(_paymentRef);
      if (!mounted || _hasNavigated) return;

      if (payment.status == 'CONFIRMED' || payment.status == 'PAID') {
        _hasNavigated = true;
        _pollTimer?.cancel();
        _countdownTimer?.cancel();
        context.go('/booking/success', extra: {'bookingId': _bookingId});
      } else if (payment.status == 'FAILED') {
        _pollTimer?.cancel();
        _countdownTimer?.cancel();
        setState(
            () => _errorMessage = payment.failureReason ?? 'Payment failed');
      }
    } catch (_) {
      // Silently retry on next poll
    }
  }

  String _formatTime(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kNavy,
      body: Stack(
        alignment: Alignment.center,
        children: [
          // Pulsing rings
          ..._buildPulseRings(),

          // Main content
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Chapa icon
              Container(
                width: 64,
                height: 64,
                decoration: const BoxDecoration(
                  color: AppColors.telebirr,
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: Icon(
                    Icons.payment,
                    size: 28,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Title
              Text(
                _errorMessage != null
                    ? 'Payment Failed'
                    : 'Payment Pending',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),

              // Subtitle
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 48),
                child: Text(
                  _errorMessage ??
                      'Processing your Chapa payment...',
                  style: TextStyle(
                    fontSize: 14,
                    color: _errorMessage != null
                        ? Colors.red.shade300
                        : Colors.white70,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 20),

              // Animated dots (only when processing)
              if (_errorMessage == null) _buildAnimatedDots(),

              const SizedBox(height: 16),

              // Timer
              if (_errorMessage == null)
                Text(
                  'Waiting... ${_formatTime(_secondsRemaining)}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontFamily: 'monospace',
                    color: AppColors.mutedForeground,
                  ),
                ),

              // Retry button on error
              if (_errorMessage != null) ...[
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () => context.pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _kAmber,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 32, vertical: 14),
                  ),
                  child: const Text(
                    'Go Back & Try Again',
                    style: TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ],
          ),

          // Bottom info card
          if (_errorMessage == null)
            Positioned(
              bottom: 120,
              left: 32,
              right: 32,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Booking is held for 5 minutes. Slot will be released if payment times out.',
                  style: TextStyle(fontSize: 13, color: Colors.white60),
                  textAlign: TextAlign.center,
                ),
              ),
            ),

          // Having trouble link
          if (_errorMessage == null)
            Positioned(
              bottom: 80,
              child: GestureDetector(
                onTap: () => context.pop(),
                child: const Text(
                  'Having trouble? Try again',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.mutedForeground,
                    decoration: TextDecoration.underline,
                    decorationColor: AppColors.mutedForeground,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  List<Widget> _buildPulseRings() {
    return List.generate(3, (i) {
      return AnimatedBuilder(
        animation: _pulseController,
        builder: (context, child) {
          // Stagger each ring by 0.33 phase
          final phase = (_pulseController.value + i * 0.33) % 1.0;
          final scale = 1.0 + phase * 1.5;
          final opacity = (0.5 - phase * 0.5).clamp(0.0, 1.0);
          return Transform.scale(
            scale: scale,
            child: Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.telebirr.withValues(alpha: opacity),
                  width: 2,
                ),
              ),
            ),
          );
        },
      );
    });
  }

  Widget _buildAnimatedDots() {
    return AnimatedBuilder(
      animation: _dotsController,
      builder: (context, child) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(3, (i) {
            final phase = (_dotsController.value + i * 0.3) % 1.0;
            final opacity = (0.3 + 0.7 * (1 - (phase - 0.5).abs() * 2))
                .clamp(0.3, 1.0);
            return Container(
              width: 8,
              height: 8,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: _kAmber.withValues(alpha: opacity),
                shape: BoxShape.circle,
              ),
            );
          }),
        );
      },
    );
  }
}
