import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../slots/presentation/providers/slots_provider.dart';
import '../../../slots/domain/models/slot_models.dart';

const _kNavy = Color(0xFF1B3A5C);
const _kAmber = Color(0xFFE8A020);
const _kGreen = Color(0xFF16A34A);
const _kSkyBlue = Color(0xFF2E75B6);

class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
  }

  String get _dateKey =>
      DateFormat('yyyy-MM-dd').format(_selectedDate);

  List<DateTime> get _weekDays {
    final start =
        _selectedDate.subtract(Duration(days: _selectedDate.weekday - 1));
    return List.generate(7, (i) => start.add(Duration(days: i)));
  }

  /// Generate all 1-hour time slots from 6 AM to 10 PM.
  List<String> get _timeLabels {
    return List.generate(16, (i) {
      final hour = 6 + i;
      final amPm = hour >= 12 ? 'PM' : 'AM';
      final h = hour > 12
          ? hour - 12
          : hour == 0
              ? 12
              : hour;
      return '$h:00 $amPm';
    });
  }

  String _endTimeLabel(int index) {
    final hour = 6 + index + 1;
    final amPm = hour >= 12 ? 'PM' : 'AM';
    final h = hour > 12
        ? hour - 12
        : hour == 0
            ? 12
            : hour;
    return '$h:00 $amPm';
  }

  /// Map a Slot.startTime (e.g. "06:00") to its row index.
  int? _slotRowIndex(String startTime) {
    final parts = startTime.split(':');
    if (parts.length < 2) return null;
    final hour = int.tryParse(parts[0]);
    if (hour == null) return null;
    final idx = hour - 6;
    return (idx >= 0 && idx < 16) ? idx : null;
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    final availability = ref.watch(availabilityProvider(_dateKey));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          _buildDateHeader(),
          _buildLegend(),
          const SizedBox(height: 4),
          Expanded(
            child: availability.when(
              data: (grid) => _buildGrid(grid),
              loading: () => const Center(
                child: CircularProgressIndicator(color: _kAmber),
              ),
              error: (e, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.error_outline,
                          size: 48, color: AppColors.destructive),
                      const SizedBox(height: 12),
                      Text(
                        'Failed to load availability',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: _kNavy,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        e.toString(),
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.mutedForeground),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => ref.invalidate(
                            availabilityProvider(_dateKey)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _kAmber,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Date Header ──────────────────────────────────────────────

  Widget _buildDateHeader() {
    final today = DateTime.now();
    return Container(
      color: AppColors.card,
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Navigation row
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left, color: _kNavy),
                    onPressed: () => setState(() {
                      _selectedDate =
                          _selectedDate.subtract(const Duration(days: 1));
                    }),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => setState(() => _selectedDate = today),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        border: Border.all(color: _kAmber),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'Today',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: _kAmber,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    DateFormat('EEE, MMM d yyyy').format(_selectedDate),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: _kNavy,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.chevron_right, color: _kNavy),
                    onPressed: () => setState(() {
                      _selectedDate =
                          _selectedDate.add(const Duration(days: 1));
                    }),
                  ),
                ],
              ),
            ),

            // Horizontal week scroller
            SizedBox(
              height: 64,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                itemCount: _weekDays.length,
                itemBuilder: (context, i) {
                  final day = _weekDays[i];
                  final isSelected = _isSameDay(day, _selectedDate);
                  final isToday = _isSameDay(day, today);
                  return GestureDetector(
                    onTap: () => setState(() => _selectedDate = day),
                    child: Container(
                      width: 48,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: isSelected ? _kAmber : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                        border: isToday && !isSelected
                            ? Border.all(color: _kAmber, width: 1.5)
                            : null,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            DateFormat('E').format(day).substring(0, 3),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: isSelected
                                  ? Colors.white
                                  : AppColors.mutedForeground,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${day.day}',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: isSelected ? Colors.white : _kNavy,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  // ── Legend ────────────────────────────────────────────────────

  Widget _buildLegend() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          _legendDot(_kGreen, 'Free'),
          _legendDot(Colors.grey.shade400, 'Past'),
          _legendDot(Colors.red.shade300, 'Occupied'),
          _legendDot(_kAmber, 'Mine'),
          _legendDot(Colors.grey.shade700, 'Blocked'),
        ],
      ),
    );
  }

  Widget _legendDot(Color color, String label) {
    return Expanded(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 10,
                color: AppColors.mutedForeground,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  // ── Main Grid ────────────────────────────────────────────────

  Widget _buildGrid(AvailabilityGrid grid) {
    final courts = grid.courts;
    // Build a lookup: (courtIdx, rowIdx) -> Slot
    final slotMap = <String, Slot>{};
    for (var ci = 0; ci < courts.length; ci++) {
      for (final slot in courts[ci].slots) {
        final ri = _slotRowIndex(slot.startTime);
        if (ri != null) {
          slotMap['$ci-$ri'] = slot;
        }
      }
    }

    return SingleChildScrollView(
      child: Column(
        children: [
          // Court column headers
          _buildCourtHeaders(courts),
          // Time rows
          ...List.generate(_timeLabels.length, (rowIdx) {
            return _buildTimeRow(rowIdx, courts, slotMap);
          }),
          const SizedBox(height: 80), // padding for bottom nav
        ],
      ),
    );
  }

  Widget _buildCourtHeaders(List<CourtSlots> courts) {
    return Container(
      color: AppColors.card,
      child: Row(
        children: [
          const SizedBox(
            width: 72,
            child: Center(
              child: Text(
                'Time',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.mutedForeground,
                ),
              ),
            ),
          ),
          ...courts.map((court) {
            return Expanded(
              child: Column(
                children: [
                  const SizedBox(height: 6),
                  Icon(Icons.flight, size: 12, color: _kSkyBlue),
                  const SizedBox(height: 2),
                  Text(
                    court.displayName.isNotEmpty
                        ? court.displayName
                        : court.courtName,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: _kNavy,
                    ),
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildTimeRow(
      int rowIdx, List<CourtSlots> courts, Map<String, Slot> slotMap) {
    return Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: AppColors.border.withValues(alpha: 0.5),
            width: 0.5,
          ),
        ),
      ),
      child: Row(
        children: [
          // Time label
          SizedBox(
            width: 72,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    _timeLabels[rowIdx],
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: _kNavy,
                    ),
                  ),
                  Text(
                    'to ${_endTimeLabel(rowIdx)}',
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppColors.mutedForeground,
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Court cells
          ...List.generate(courts.length, (ci) {
            final slot = slotMap['$ci-$rowIdx'];
            return Expanded(
              child: _buildCell(slot, courts[ci], rowIdx),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildCell(Slot? slot, CourtSlots court, int rowIdx) {
    if (slot == null) {
      // No data for this slot — treat as free
      return _freeCell(court, rowIdx, null);
    }

    switch (slot.status) {
      case SlotStatus.free:
        return _freeCell(court, rowIdx, slot);
      case SlotStatus.past:
        return _statusCell('Past', Colors.grey.shade300, Colors.grey);
      case SlotStatus.occupied:
        if (slot.isMyBooking) {
          return _myBookingCell();
        }
        return _statusCell('Occupied', Colors.red.shade100, Colors.red.shade700);
      case SlotStatus.locked:
        return _statusCell('Locked', Colors.orange.shade100, Colors.orange);
      case SlotStatus.blocked:
        return _statusCell('Blocked', Colors.grey.shade600, Colors.white70);
    }
  }

  Widget _freeCell(CourtSlots court, int rowIdx, Slot? slot) {
    return GestureDetector(
      onTap: () => _showBookingSheet(court, rowIdx, slot),
      child: Container(
        height: 56,
        margin: const EdgeInsets.all(0.5),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(4),
          border: const Border(
            left: BorderSide(color: _kGreen, width: 3),
          ),
        ),
        child: const Center(
          child: Text(
            'Free',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: _kGreen,
            ),
          ),
        ),
      ),
    );
  }

  Widget _myBookingCell() {
    return Container(
      height: 56,
      margin: const EdgeInsets.all(0.5),
      decoration: BoxDecoration(
        color: _kAmber.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Center(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.star, size: 12, color: _kAmber),
            SizedBox(width: 2),
            Text(
              'My Booking',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: _kAmber,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusCell(String label, Color bg, Color fg) {
    return Container(
      height: 56,
      margin: const EdgeInsets.all(0.5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Center(
        child: Text(
          label,
          style: TextStyle(fontSize: 11, color: fg),
        ),
      ),
    );
  }

  // ── Bottom Sheet ─────────────────────────────────────────────

  void _showBookingSheet(CourtSlots court, int rowIdx, Slot? slot) {
    int selectedDuration = 1;

    final ratePerHour = slot?.pricePreview?.ratePerHour ?? '350';
    final isPeak = slot?.pricePreview?.isPeak ?? false;
    final rateType = slot?.pricePreview?.rateType ?? (isPeak ? 'Peak' : 'Standard');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final rateNum = double.tryParse(ratePerHour) ?? 350;
            final total = (rateNum * selectedDuration).toStringAsFixed(0);

            return Padding(
              padding: EdgeInsets.only(
                left: 24,
                right: 24,
                top: 12,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 32,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Drag handle
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.border,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Court name + close
                  Row(
                    children: [
                      const Icon(Icons.flight, size: 18, color: _kAmber),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${court.displayName.isNotEmpty ? court.displayName : court.courtName} Court',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: _kNavy,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close,
                            size: 20, color: AppColors.mutedForeground),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),

                  // Date
                  Text(
                    DateFormat('EEEE, d MMMM yyyy').format(_selectedDate),
                    style: const TextStyle(
                        fontSize: 14, color: AppColors.foreground),
                  ),
                  const SizedBox(height: 4),

                  // Time
                  Row(
                    children: [
                      const Icon(Icons.access_time,
                          size: 16, color: _kSkyBlue),
                      const SizedBox(width: 8),
                      Text(
                        '${_timeLabels[rowIdx]} – ${_endTimeLabel(rowIdx)}',
                        style: const TextStyle(
                            fontSize: 14, color: _kSkyBlue),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),
                  const Divider(color: AppColors.border),
                  const SizedBox(height: 12),

                  // Duration selector
                  const Text(
                    'Select Duration:',
                    style: TextStyle(fontSize: 14, color: AppColors.foreground),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [1, 2].map((d) {
                      final isActive = selectedDuration == d;
                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                              right: d == 1 ? 8 : 0, left: d == 2 ? 8 : 0),
                          child: GestureDetector(
                            onTap: () =>
                                setSheetState(() => selectedDuration = d),
                            child: Container(
                              height: 40,
                              decoration: BoxDecoration(
                                color: isActive ? _kAmber : Colors.transparent,
                                borderRadius: BorderRadius.circular(20),
                                border: isActive
                                    ? null
                                    : Border.all(color: _kNavy),
                              ),
                              child: Center(
                                child: Text(
                                  '$d Hour${d > 1 ? 's' : ''}',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: isActive ? Colors.white : _kNavy,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 16),

                  // Price
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '$total ETB',
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          color: _kAmber,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.info_outline,
                          size: 14, color: AppColors.mutedForeground),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$rateType Rate',
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.mutedForeground),
                  ),

                  const SizedBox(height: 20),

                  // Book Now button
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(ctx);
                        // Build the start time in HH:mm format for the API
                        final startHour = 6 + rowIdx;
                        final startTimeStr =
                            '${startHour.toString().padLeft(2, '0')}:00';
                        context.push('/booking/confirm', extra: {
                          'courtId': court.courtId,
                          'courtName': court.displayName.isNotEmpty
                              ? court.displayName
                              : court.courtName,
                          'date': _dateKey,
                          'startTime': startTimeStr,
                          'duration': selectedDuration,
                        });
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _kAmber,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 4,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 22,
                            height: 22,
                            decoration: const BoxDecoration(
                              color: AppColors.telebirr,
                              shape: BoxShape.circle,
                            ),
                            child: const Center(
                              child: Text(
                                'T',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'Book Now',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Cancel link
                  Center(
                    child: GestureDetector(
                      onTap: () => Navigator.pop(ctx),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.mutedForeground,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
