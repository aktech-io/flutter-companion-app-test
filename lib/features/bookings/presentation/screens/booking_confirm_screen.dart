import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/network/api_response.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../auth/domain/models/auth_models.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../coaches/domain/models/coach_models.dart';
import '../../../coaches/presentation/providers/coaches_provider.dart';
import '../../../credits/presentation/providers/credits_provider.dart';
import '../../../payments/data/chapa_payment_service.dart';
import '../../../pricing/data/pricing_service.dart';
import '../../../pricing/domain/models/pricing_models.dart';
import '../../data/bookings_service.dart';
import '../widgets/player_selector.dart';

const _kNavy = Color(0xFF1B3A5C);
const _kAmber = Color(0xFFE8A020);
const _kGreen = Color(0xFF16A34A);

enum _PaymentMethod { credits, chapa }

class BookingConfirmScreen extends ConsumerStatefulWidget {
  const BookingConfirmScreen({super.key});

  @override
  ConsumerState<BookingConfirmScreen> createState() =>
      _BookingConfirmScreenState();
}

class _BookingConfirmScreenState extends ConsumerState<BookingConfirmScreen> {
  bool _agreedToTerms = false;
  bool _isSubmitting = false;
  PriceResult? _price;
  bool _priceLoading = true;
  String? _priceError;
  _PaymentMethod _paymentMethod = _PaymentMethod.chapa;
  List<SelectedPlayer> _selectedPlayers = [];
  Coach? _selectedCoach;

  // Booking params from GoRouter extra
  late String _courtId;
  late String _courtName;
  late String _date;
  late String _startTime;
  late int _duration;
  String? _coachId;
  String? _coachName;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final extra = GoRouterState.of(context).extra as Map<String, dynamic>?;
    if (extra != null) {
      _courtId = extra['courtId'] as String? ?? '';
      _courtName = extra['courtName'] as String? ?? 'Court';
      _date = extra['date'] as String? ?? '';
      _startTime = extra['startTime'] as String? ?? '';
      _duration = extra['duration'] as int? ?? 1;
      _coachId = extra['coachId'] as String?;
      _coachName = extra['coachName'] as String?;
      _fetchPrice();
    }
  }

  Future<void> _fetchPrice() async {
    setState(() {
      _priceLoading = true;
      _priceError = null;
    });
    try {
      final result = await PricingService().calculatePrice(
        courtId: _courtId,
        date: _date,
        startTime: _startTime,
        durationHrs: _duration,
      );
      if (mounted) {
        setState(() {
          _price = result;
          _priceLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _priceError = e.toString();
          _priceLoading = false;
        });
      }
    }
  }

  String _formatDate(String dateStr) {
    try {
      final dt = DateTime.parse(dateStr);
      return DateFormat('EEEE, d MMMM yyyy').format(dt);
    } catch (_) {
      return dateStr;
    }
  }

  String _formatTimeRange(String start, int duration) {
    try {
      final parts = start.split(':');
      final startHour = int.parse(parts[0]);
      final endHour = startHour + duration;
      String fmt(int h) {
        final amPm = h >= 12 ? 'PM' : 'AM';
        final hh = h > 12
            ? h - 12
            : h == 0
                ? 12
                : h;
        return '$hh:00 $amPm';
      }

      return '${fmt(startHour)} – ${fmt(endHour)}';
    } catch (_) {
      return start;
    }
  }

  Future<void> _confirmBooking() async {
    if (_isSubmitting) return;
    setState(() => _isSubmitting = true);
    try {
      final useCredits = _paymentMethod == _PaymentMethod.credits;
      final result = await BookingsService().createBooking(
        courtId: _courtId,
        date: _date,
        startTime: _startTime,
        durationHours: _duration,
        players: _selectedPlayers.isNotEmpty
            ? _selectedPlayers.map((p) => p.toJson()).toList()
            : null,
        coachId: _selectedCoach?.id ?? _coachId,
        isCoachingSession: _selectedCoach != null || _coachId != null,
        useCredits: useCredits,
      );
      if (mounted) {
        if (_isFreeBooking || useCredits) {
          // Free or credit payment — go directly to success
          ref.invalidate(creditBalanceProvider);
          context.go('/booking/success', extra: {
            'bookingId': result.booking.id,
            'bookingRef': result.booking.bookingRef,
          });
        } else {
          // Launch Chapa SDK inline checkout
          final user = ref.read(authProvider).user;
          final nameParts = (user?.fullName ?? 'ALPA User').split(' ');
          final firstName = nameParts.first;
          final lastName = nameParts.length > 1
              ? nameParts.sublist(1).join(' ')
              : firstName;
          final bookingId = result.booking.id;

          if (!mounted) return;
          ChapaPaymentService.pay(
            context: context,
            amount: _price?.finalAmount ?? '0',
            email: user?.email ?? 'user@alpa.tennis',
            phone: user?.phone ?? '',
            firstName: firstName,
            lastName: lastName,
            txRef: result.paymentRef ?? 'tx-$bookingId',
            onFinished: (status, txRef, message) {
              if (!mounted) return;
              // Pop the Chapa SDK screen first
              Navigator.of(context).popUntil((route) => route.isFirst);
              if (status == 'paymentSuccessful' || status == 'success') {
                context.go('/booking/success', extra: {
                  'bookingId': bookingId,
                });
              } else {
                setState(() => _isSubmitting = false);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      status == 'paymentCancelled' || status == 'cancelled'
                          ? 'Payment cancelled. Your slot is held for 5 minutes.'
                          : 'Payment failed: $message',
                    ),
                    backgroundColor: AppColors.destructive,
                  ),
                );
              }
            },
          );
        }
      }
    } on ApiRequestException catch (e) {
      if (mounted) {
        setState(() => _isSubmitting = false);
        final msg = e.code == 'INSUFFICIENT_CREDITS'
            ? 'Insufficient booking credits'
            : 'Booking failed: ${e.userMessage}';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(msg),
            backgroundColor: AppColors.destructive,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSubmitting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Booking failed: $e'),
            backgroundColor: AppColors.destructive,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.card,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: _kNavy),
          onPressed: () => context.pop(),
        ),
        title: const Text(
          'Confirm Booking',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: _kNavy,
          ),
        ),
      ),
      body: _priceLoading
          ? const Center(child: CircularProgressIndicator(color: _kAmber))
          : _priceError != null
              ? _buildError()
              : _buildContent(),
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
            Text(
              'Could not load pricing',
              style: TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w600, color: _kNavy),
            ),
            const SizedBox(height: 8),
            Text(_priceError ?? '',
                style: const TextStyle(
                    fontSize: 12, color: AppColors.mutedForeground),
                textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _fetchPrice,
              style: ElevatedButton.styleFrom(
                  backgroundColor: _kAmber, foregroundColor: Colors.white),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  bool get _isFreeBooking {
    final allPilot = _selectedPlayers.isNotEmpty &&
        _selectedPlayers.every((p) => p.memberTier == MemberTier.pilot);
    if (allPilot) return true;
    final amount = double.tryParse(_price?.finalAmount ?? '0') ?? 0;
    return amount <= 0;
  }

  Widget _buildContent() {
    final price = _price!;
    final creditAsync = ref.watch(creditBalanceProvider);
    final coachesAsync = ref.watch(coachesListProvider);

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Summary Card ───────────────────────────
                Container(
                  width: double.infinity,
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
                    border: const Border(
                      top: BorderSide(color: _kNavy, width: 4),
                    ),
                  ),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.flight, size: 18, color: _kAmber),
                          const SizedBox(width: 8),
                          Text(
                            '$_courtName Court',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: _kNavy,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _infoRow(Icons.calendar_today, _formatDate(_date)),
                      const SizedBox(height: 6),
                      _infoRow(Icons.access_time,
                          _formatTimeRange(_startTime, _duration)),
                      const SizedBox(height: 6),
                      _infoRow(
                          Icons.timelapse, '$_duration hour${_duration > 1 ? 's' : ''}'),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: _kAmber.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          price.isPeak ? 'Peak Rate' : 'Standard Rate',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: _kAmber,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // ── Player Selector ──────────────────────
                PlayerSelector(
                  onChanged: (players) =>
                      setState(() => _selectedPlayers = players),
                ),

                const SizedBox(height: 16),

                // ── Coach Picker (optional) ──────────────
                Container(
                  width: double.infinity,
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
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.sports, size: 18, color: _kNavy),
                          const SizedBox(width: 8),
                          const Text(
                            'Add Coach (Optional)',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: _kNavy,
                            ),
                          ),
                        ],
                      ),
                      if (_coachName != null) ...[
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: _kGreen.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.check_circle, size: 16, color: _kGreen),
                              const SizedBox(width: 8),
                              Text(_coachName!, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                              const Spacer(),
                              GestureDetector(
                                onTap: () => setState(() {
                                  _coachId = null;
                                  _coachName = null;
                                  _selectedCoach = null;
                                }),
                                child: const Icon(Icons.close, size: 16, color: AppColors.mutedForeground),
                              ),
                            ],
                          ),
                        ),
                      ] else if (_selectedCoach != null) ...[
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: _kGreen.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.check_circle, size: 16, color: _kGreen),
                              const SizedBox(width: 8),
                              Text(_selectedCoach!.fullName, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                              if (_selectedCoach!.coachingFeePerHour != null) ...[
                                const SizedBox(width: 8),
                                Text('${_selectedCoach!.coachingFeePerHour} ETB/hr', style: const TextStyle(fontSize: 11, color: _kAmber)),
                              ],
                              const Spacer(),
                              GestureDetector(
                                onTap: () => setState(() => _selectedCoach = null),
                                child: const Icon(Icons.close, size: 16, color: AppColors.mutedForeground),
                              ),
                            ],
                          ),
                        ),
                      ] else ...[
                        const SizedBox(height: 10),
                        coachesAsync.when(
                          loading: () => const SizedBox.shrink(),
                          error: (_, __) => const SizedBox.shrink(),
                          data: (coaches) {
                            final available = coaches.where((c) => c.availableForBooking).toList();
                            if (available.isEmpty) {
                              return const Text('No coaches available',
                                  style: TextStyle(fontSize: 12, color: AppColors.mutedForeground));
                            }
                            return Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: available.take(4).map((c) => GestureDetector(
                                    onTap: () => setState(() => _selectedCoach = c),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                      decoration: BoxDecoration(
                                        border: Border.all(color: AppColors.border),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(c.fullName, style: const TextStyle(fontSize: 13)),
                                    ),
                                  )).toList(),
                            );
                          },
                        ),
                      ],
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // ── Price Breakdown ────────────────────────
                Container(
                  width: double.infinity,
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
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _priceRow(
                        'Court Fee ($_duration hr x ${price.ratePerHour} ETB)',
                        '${price.subtotal} ETB',
                      ),
                      if (price.discountAmount != '0' &&
                          price.discountAmount != '0.00')
                        _priceRow(
                          'Member Discount (${price.discountPercent}%)',
                          '-${price.discountAmount} ETB',
                          valueColor: _kGreen,
                        ),
                      const SizedBox(height: 8),
                      const Divider(color: AppColors.border),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: _kNavy,
                            ),
                          ),
                          Text(
                            '${price.finalAmount} ETB',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: _kAmber,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // ── Payment Method Picker ──────────────────
                if (!_isFreeBooking) Container(
                  width: double.infinity,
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
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Payment Method',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: _kNavy,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Credits option
                      _paymentOption(
                        method: _PaymentMethod.credits,
                        icon: Icons.monetization_on,
                        iconColor: _kAmber,
                        title: 'Pay with Booking Credits',
                        subtitle: creditAsync.when(
                          loading: () => 'Loading credits...',
                          error: (_, __) => 'Could not load credits',
                          data: (credits) => 'Available: ETB ${credits.creditBalance}',
                        ),
                        enabled: creditAsync.whenOrNull(
                              data: (credits) {
                                final balance =
                                    double.tryParse(credits.creditBalance) ?? 0;
                                final needed =
                                    double.tryParse(price.finalAmount) ?? 0;
                                return balance >= needed;
                              },
                            ) ??
                            false,
                        disabledReason: 'Insufficient credits',
                      ),
                      const SizedBox(height: 8),

                      // Chapa option (Telebirr, CBEBirr, M-Pesa, E-birr)
                      _paymentOption(
                        method: _PaymentMethod.chapa,
                        icon: Icons.payment,
                        iconColor: AppColors.telebirr,
                        title: 'Pay with Chapa',
                        subtitle: 'Telebirr, CBEBirr, M-Pesa & more',
                        enabled: true,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // ── Terms Checkbox ─────────────────────────
                GestureDetector(
                  onTap: () =>
                      setState(() => _agreedToTerms = !_agreedToTerms),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 22,
                        height: 22,
                        margin: const EdgeInsets.only(top: 2),
                        decoration: BoxDecoration(
                          color: _agreedToTerms ? _kNavy : Colors.transparent,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                            color: _agreedToTerms
                                ? _kNavy
                                : AppColors.border,
                            width: 2,
                          ),
                        ),
                        child: _agreedToTerms
                            ? const Icon(Icons.check,
                                size: 16, color: Colors.white)
                            : null,
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'I agree to ALPA Tennis booking terms and cancellation policy',
                          style: TextStyle(
                              fontSize: 12, color: AppColors.mutedForeground),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        // ── Confirm Button ───────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          child: Column(
            children: [
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _agreedToTerms && !_isSubmitting
                      ? _confirmBooking
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        _agreedToTerms ? _kAmber : AppColors.muted,
                    foregroundColor:
                        _agreedToTerms ? Colors.white : AppColors.mutedForeground,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: _agreedToTerms ? 4 : 0,
                  ),
                  child: _isSubmitting
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          _isFreeBooking
                              ? 'Confirm Booking (Free)'
                              : 'Confirm & Pay ${_price?.finalAmount ?? ''} ETB',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.lock, size: 12, color: AppColors.mutedForeground),
                  const SizedBox(width: 4),
                  Text(
                    _paymentMethod == _PaymentMethod.credits
                        ? 'Instant confirmation with credits'
                        : 'Secured by Chapa',
                    style: const TextStyle(
                        fontSize: 11, color: AppColors.mutedForeground),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _paymentOption({
    required _PaymentMethod method,
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required bool enabled,
    String? disabledReason,
  }) {
    final selected = _paymentMethod == method;
    final canSelect = enabled;

    return GestureDetector(
      onTap: canSelect ? () => setState(() => _paymentMethod = method) : null,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected
              ? _kNavy.withValues(alpha: 0.06)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected
                ? _kNavy
                : AppColors.border,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 18, color: iconColor),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: canSelect ? _kNavy : AppColors.mutedForeground,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    !canSelect && disabledReason != null
                        ? disabledReason
                        : subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: !canSelect
                          ? AppColors.destructive
                          : AppColors.mutedForeground,
                    ),
                  ),
                ],
              ),
            ),
            if (selected)
              const Icon(Icons.check_circle, size: 20, color: _kNavy)
            else
              Icon(
                Icons.radio_button_unchecked,
                size: 20,
                color: canSelect ? AppColors.mutedForeground : AppColors.border,
              ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 14, color: AppColors.mutedForeground),
        const SizedBox(width: 8),
        Text(
          text,
          style: const TextStyle(fontSize: 14, color: AppColors.foreground),
        ),
      ],
    );
  }

  Widget _priceRow(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              label,
              style:
                  const TextStyle(fontSize: 14, color: AppColors.foreground),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: valueColor ?? AppColors.foreground,
            ),
          ),
        ],
      ),
    );
  }
}
