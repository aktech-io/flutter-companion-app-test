import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/network/api_response.dart';
import '../../../courts/data/courts_service.dart';
import '../../../courts/domain/models/court_models.dart';
import '../../../slots/data/slots_service.dart';
import '../../../slots/domain/models/slot_models.dart';
import '../../../pricing/data/pricing_service.dart';
import '../../../pricing/domain/models/pricing_models.dart';
import '../providers/bookings_provider.dart';

final _courtsServiceProvider = Provider((ref) => CourtsService());

class CreateBookingScreen extends ConsumerStatefulWidget {
  final String? initialCourtId;
  final String? initialDate;
  final String? initialTime;

  const CreateBookingScreen({
    super.key,
    this.initialCourtId,
    this.initialDate,
    this.initialTime,
  });

  @override
  ConsumerState<CreateBookingScreen> createState() =>
      _CreateBookingScreenState();
}

class _CreateBookingScreenState extends ConsumerState<CreateBookingScreen> {
  int _step = 0; // 0=court, 1=date/slots, 2=guests, 3=confirm
  bool _isLoading = false;
  String? _error;

  // Step 0: Court selection
  List<CourtResponse>? _courts;
  CourtResponse? _selectedCourt;

  // Step 1: Date & slot selection
  DateTime _selectedDate = DateTime.now();
  AvailabilityGrid? _availability;
  final List<Slot> _selectedSlots = [];

  // Step 2: Guests
  final List<TextEditingController> _guestControllers = [];

  // Step 3: Price
  PriceResult? _priceResult;

  @override
  void initState() {
    super.initState();
    _loadCourts();
    if (widget.initialDate != null) {
      _selectedDate = DateTime.parse(widget.initialDate!);
    }
  }

  @override
  void dispose() {
    for (final c in _guestControllers) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _loadCourts() async {
    setState(() => _isLoading = true);
    try {
      final service = ref.read(_courtsServiceProvider);
      _courts = await service.listCourts(status: CourtStatus.active);
      if (widget.initialCourtId != null) {
        _selectedCourt = _courts?.firstWhere(
          (c) => c.id == widget.initialCourtId,
          orElse: () => _courts!.first,
        );
        if (_selectedCourt != null) {
          _step = 1;
          await _loadAvailability();
        }
      }
    } catch (e) {
      _error = e.toString();
    }
    if (mounted) setState(() => _isLoading = false);
  }

  Future<void> _loadAvailability() async {
    if (_selectedCourt == null) return;
    setState(() {
      _isLoading = true;
      _selectedSlots.clear();
    });
    try {
      final service = SlotsService();
      _availability = await service.getAvailability(
        date: DateFormat('yyyy-MM-dd').format(_selectedDate),
        courtId: _selectedCourt!.id,
      );
    } catch (e) {
      _error = e.toString();
    }
    if (mounted) setState(() => _isLoading = false);
  }

  Future<void> _lockAndCalculate() async {
    if (_selectedSlots.isEmpty || _selectedCourt == null) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final dateStr = DateFormat('yyyy-MM-dd').format(_selectedDate);
    final startTime = _selectedSlots.first.startTime;
    final guestNames = _guestControllers
        .map((c) => c.text.trim())
        .where((n) => n.isNotEmpty)
        .toList();

    try {
      final slotsService = SlotsService();
      // Lock each selected slot individually
      for (final slot in _selectedSlots) {
        await slotsService.lockSlot(
          courtId: _selectedCourt!.id,
          date: dateStr,
          startTime: slot.startTime,
        );
      }

      final pricingService = PricingService();
      _priceResult = await pricingService.calculatePrice(
        courtId: _selectedCourt!.id,
        date: dateStr,
        startTime: startTime,
        durationHrs: _selectedSlots.length,
        guestCount: guestNames.length,
      );

      setState(() {
        _step = 3;
        _isLoading = false;
      });
    } on ApiRequestException catch (e) {
      setState(() {
        _error = e.userMessage;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _confirmBooking() async {
    if (_selectedCourt == null || _selectedSlots.isEmpty) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final dateStr = DateFormat('yyyy-MM-dd').format(_selectedDate);
    final guestNames = _guestControllers
        .map((c) => c.text.trim())
        .where((n) => n.isNotEmpty)
        .toList();

    try {
      final service = ref.read(bookingsServiceProvider);
      await service.createBooking(
        courtId: _selectedCourt!.id,
        date: dateStr,
        startTime: _selectedSlots.first.startTime,
        durationHours: _selectedSlots.length,
        guestNames: guestNames.isNotEmpty ? guestNames : null,
      );

      ref.read(bookingsListProvider.notifier).refresh();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Booking created successfully!'),
            backgroundColor: AppColors.success,
          ),
        );
        context.go('/bookings');
      }
    } on ApiRequestException catch (e) {
      setState(() {
        _error = e.userMessage;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Create Booking'),
        backgroundColor: AppColors.card,
        foregroundColor: AppColors.foreground,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.go('/bookings'),
        ),
      ),
      body: Column(
        children: [
          _buildStepIndicator(),
          if (_error != null)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.destructive.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(_error!,
                  style: const TextStyle(
                      color: AppColors.destructive, fontSize: 13)),
            ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _buildCurrentStep(),
          ),
        ],
      ),
    );
  }

  Widget _buildStepIndicator() {
    const steps = ['Court', 'Date & Slots', 'Guests', 'Confirm'];
    return Container(
      color: AppColors.card,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: List.generate(steps.length, (i) {
          final isActive = i == _step;
          final isDone = i < _step;
          return Expanded(
            child: Row(
              children: [
                CircleAvatar(
                  radius: 12,
                  backgroundColor: isDone
                      ? AppColors.success
                      : isActive
                          ? AppColors.primary
                          : AppColors.muted,
                  child: isDone
                      ? const Icon(Icons.check, size: 14,
                          color: AppColors.successForeground)
                      : Text('${i + 1}',
                          style: TextStyle(
                            fontSize: 11,
                            color: isActive
                                ? AppColors.primaryForeground
                                : AppColors.mutedForeground,
                          )),
                ),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(steps[i],
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight:
                            isActive ? FontWeight.w600 : FontWeight.w400,
                        color: isActive
                            ? AppColors.foreground
                            : AppColors.mutedForeground,
                      ),
                      overflow: TextOverflow.ellipsis),
                ),
                if (i < steps.length - 1)
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4),
                    child: Icon(Icons.chevron_right,
                        size: 14, color: AppColors.mutedForeground),
                  ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildCurrentStep() {
    return switch (_step) {
      0 => _buildCourtStep(),
      1 => _buildDateSlotsStep(),
      2 => _buildGuestsStep(),
      3 => _buildConfirmStep(),
      _ => const SizedBox.shrink(),
    };
  }

  // Step 0: Select court
  Widget _buildCourtStep() {
    if (_courts == null || _courts!.isEmpty) {
      return const Center(
          child: Text('No courts available',
              style: TextStyle(color: AppColors.mutedForeground)));
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: _courts!.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final court = _courts![index];
        return Card(
          elevation: 0,
          color: AppColors.card,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: ListTile(
            leading: const Icon(Icons.sports_tennis, color: AppColors.primary),
            title: Text(court.displayName,
                style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text(court.operatingHours.summary,
                style: const TextStyle(
                    fontSize: 12, color: AppColors.mutedForeground)),
            trailing:
                const Icon(Icons.chevron_right, color: AppColors.mutedForeground),
            onTap: () async {
              _selectedCourt = court;
              setState(() => _step = 1);
              await _loadAvailability();
            },
          ),
        );
      },
    );
  }

  // Step 1: Date & slot selection
  Widget _buildDateSlotsStep() {
    final courtSlots = _availability?.courts.firstWhere(
      (c) => c.courtId == _selectedCourt?.id,
      orElse: () => CourtSlots(
          courtId: '', courtName: '', displayName: '', slots: []),
    );
    final freeSlots =
        courtSlots?.slots.where((s) => s.status == SlotStatus.free).toList() ??
            [];

    return Column(
      children: [
        // Date picker row
        Container(
          color: AppColors.card,
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              const Icon(Icons.calendar_today,
                  size: 18, color: AppColors.primary),
              const SizedBox(width: 8),
              Text(DateFormat('EEE, MMM d, yyyy').format(_selectedDate),
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 15)),
              const Spacer(),
              TextButton(
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _selectedDate,
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 30)),
                  );
                  if (picked != null) {
                    _selectedDate = picked;
                    await _loadAvailability();
                  }
                },
                child: const Text('Change'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Select time slots (${_selectedSlots.length} selected)',
              style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.foreground),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: freeSlots.isEmpty
              ? const Center(
                  child: Text('No available slots',
                      style:
                          TextStyle(color: AppColors.mutedForeground)))
              : ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: freeSlots.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 6),
                  itemBuilder: (context, index) {
                    final slot = freeSlots[index];
                    final isSelected = _selectedSlots.contains(slot);
                    return Card(
                      elevation: 0,
                      color: isSelected
                          ? AppColors.primary.withValues(alpha: 0.1)
                          : AppColors.card,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                        side: BorderSide(
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.border,
                        ),
                      ),
                      child: ListTile(
                        dense: true,
                        title: Text('${slot.startTime} - ${slot.endTime}',
                            style: const TextStyle(
                                fontWeight: FontWeight.w600)),
                        subtitle: slot.pricePreview != null
                            ? Text(
                                'ETB ${slot.pricePreview!.ratePerHour}/hr${slot.pricePreview!.isPeak ? " (Peak)" : ""}',
                                style: const TextStyle(fontSize: 12))
                            : null,
                        trailing: isSelected
                            ? const Icon(Icons.check_circle,
                                color: AppColors.primary)
                            : const Icon(Icons.radio_button_unchecked,
                                color: AppColors.mutedForeground),
                        onTap: () {
                          setState(() {
                            if (isSelected) {
                              _selectedSlots.remove(slot);
                            } else {
                              _selectedSlots.add(slot);
                              // Sort by start time
                              _selectedSlots.sort((a, b) =>
                                  a.startTime.compareTo(b.startTime));
                            }
                          });
                        },
                      ),
                    );
                  },
                ),
        ),
        _buildBottomBar(
          onBack: () => setState(() => _step = 0),
          onNext: _selectedSlots.isNotEmpty
              ? () => setState(() => _step = 2)
              : null,
          nextLabel: 'Next: Guests',
        ),
      ],
    );
  }

  // Step 2: Guest names
  Widget _buildGuestsStep() {
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text('Add guest names (optional)',
                  style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.foreground)),
              const SizedBox(height: 4),
              const Text(
                  'Guest surcharges may apply per your club pricing rules.',
                  style: TextStyle(
                      fontSize: 12, color: AppColors.mutedForeground)),
              const SizedBox(height: 16),
              ..._guestControllers.asMap().entries.map((entry) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: TextField(
                    controller: entry.value,
                    decoration: InputDecoration(
                      labelText: 'Guest ${entry.key + 1}',
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.remove_circle_outline,
                            color: AppColors.destructive),
                        onPressed: () {
                          setState(() {
                            _guestControllers[entry.key].dispose();
                            _guestControllers.removeAt(entry.key);
                          });
                        },
                      ),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                );
              }),
              TextButton.icon(
                onPressed: () {
                  setState(
                      () => _guestControllers.add(TextEditingController()));
                },
                icon: const Icon(Icons.add),
                label: const Text('Add Guest'),
              ),
            ],
          ),
        ),
        _buildBottomBar(
          onBack: () => setState(() => _step = 1),
          onNext: () => _lockAndCalculate(),
          nextLabel: 'Calculate Price',
        ),
      ],
    );
  }

  // Step 3: Confirm
  Widget _buildConfirmStep() {
    if (_priceResult == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final price = _priceResult!;
    final dateStr = DateFormat('EEE, MMM d, yyyy').format(_selectedDate);
    final guestNames = _guestControllers
        .map((c) => c.text.trim())
        .where((n) => n.isNotEmpty)
        .toList();

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _summaryCard('Booking Summary', [
                _summaryRow('Court', _selectedCourt?.displayName ?? ''),
                _summaryRow('Date', dateStr),
                _summaryRow('Time',
                    '${_selectedSlots.first.startTime} - ${_selectedSlots.last.endTime}'),
                _summaryRow(
                    'Duration', '${_selectedSlots.length} hour(s)'),
                if (guestNames.isNotEmpty)
                  _summaryRow('Guests', guestNames.join(', ')),
              ]),
              const SizedBox(height: 12),
              _summaryCard('Price Breakdown', [
                _summaryRow('Rate', 'ETB ${price.ratePerHour}/hr'),
                _summaryRow('Subtotal', 'ETB ${price.subtotal}'),
                if (double.tryParse(price.discountAmount) != null &&
                    double.parse(price.discountAmount) > 0)
                  _summaryRow('Discount (${price.discountPercent}%)',
                      '-ETB ${price.discountAmount}'),
                if (guestNames.isNotEmpty &&
                    double.tryParse(price.guestTotal) != null &&
                    double.parse(price.guestTotal) > 0)
                  _summaryRow('Guest surcharge', 'ETB ${price.guestTotal}'),
                const Divider(),
                _summaryRow('Total', 'ETB ${price.finalAmount}',
                    bold: true),
              ]),
              if (price.breakdown.isNotEmpty) ...[
                const SizedBox(height: 12),
                _summaryCard(
                  'Per-Hour Rates',
                  price.breakdown
                      .map((b) => _summaryRow(
                            '${b.startTime} - ${b.endTime}',
                            'ETB ${b.rate}${b.isPeak ? " (peak)" : ""}',
                          ))
                      .toList(),
                ),
              ],
            ],
          ),
        ),
        _buildBottomBar(
          onBack: () => setState(() => _step = 2),
          onNext: () => _confirmBooking(),
          nextLabel: 'Confirm Booking',
          nextColor: AppColors.success,
        ),
      ],
    );
  }

  Widget _summaryCard(String title, List<Widget> children) {
    return Card(
      elevation: 0,
      color: AppColors.card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.foreground)),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _summaryRow(String label, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(
                  fontSize: 13, color: AppColors.mutedForeground)),
          Text(value,
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
                  color: AppColors.foreground)),
        ],
      ),
    );
  }

  Widget _buildBottomBar({
    VoidCallback? onBack,
    VoidCallback? onNext,
    String nextLabel = 'Next',
    Color? nextColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: AppColors.card,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          if (onBack != null)
            OutlinedButton(
              onPressed: onBack,
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                    horizontal: 20, vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text('Back'),
            ),
          if (onBack != null) const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton(
              onPressed: onNext,
              style: ElevatedButton.styleFrom(
                backgroundColor: nextColor ?? AppColors.primary,
                foregroundColor: AppColors.primaryForeground,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              child: Text(nextLabel),
            ),
          ),
        ],
      ),
    );
  }
}
