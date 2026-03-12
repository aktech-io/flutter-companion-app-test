import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _selectedDate = DateTime(2026, 3, 12);
  bool _isDayView = true;

  final List<String> _courts = ['Court 1', 'Court 2', 'Court 3'];
  final List<String> _timeSlots = [
    '09:00', '10:00', '11:00', '12:00', '13:00',
    '14:00', '15:00', '16:00', '17:00',
  ];

  // Mock slot data: key = "courtIndex-timeIndex", value = status
  final Map<String, _SlotStatus> _slots = {
    '0-0': _SlotStatus('Abebe Kebede', 'CONFIRMED'),
    '0-1': _SlotStatus('Abebe Kebede', 'CONFIRMED'),
    '0-4': _SlotStatus('Sara Hailu', 'CONFIRMED'),
    '0-7': _SlotStatus('Blocked', 'BLOCKED'),
    '1-2': _SlotStatus('Dawit Tadesse', 'CONFIRMED'),
    '1-3': _SlotStatus('Dawit Tadesse', 'CONFIRMED'),
    '1-5': _SlotStatus('Meron Assefa', 'PENDING'),
    '1-8': _SlotStatus('Blocked', 'BLOCKED'),
    '2-0': _SlotStatus('Yonas Bekele', 'CONFIRMED'),
    '2-3': _SlotStatus('Tigist Wolde', 'CONFIRMED'),
    '2-4': _SlotStatus('Tigist Wolde', 'CONFIRMED'),
    '2-6': _SlotStatus('Blocked', 'BLOCKED'),
    '2-7': _SlotStatus('Blocked', 'BLOCKED'),
  };

  List<DateTime> get _weekDays {
    final start = _selectedDate.subtract(Duration(days: _selectedDate.weekday - 1));
    return List.generate(7, (i) => start.add(Duration(days: i)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Calendar'),
        backgroundColor: AppColors.card,
        foregroundColor: AppColors.foreground,
        elevation: 0,
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 12),
            decoration: BoxDecoration(
              color: AppColors.muted,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                _viewToggle('Day', _isDayView, () => setState(() => _isDayView = true)),
                _viewToggle('Week', !_isDayView, () => setState(() => _isDayView = false)),
              ],
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildDateSelector(),
          const SizedBox(height: 8),
          _buildLegend(),
          const SizedBox(height: 8),
          Expanded(child: _buildTimeGrid()),
        ],
      ),
    );
  }

  Widget _viewToggle(String label, bool isActive, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isActive ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: isActive ? AppColors.primaryForeground : AppColors.mutedForeground,
          ),
        ),
      ),
    );
  }

  Widget _buildDateSelector() {
    return Container(
      color: AppColors.card,
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left, color: AppColors.foreground),
                  onPressed: () => setState(() {
                    _selectedDate = _selectedDate.subtract(const Duration(days: 7));
                  }),
                ),
                Text(
                  _formatMonthYear(_selectedDate),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.foreground,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right, color: AppColors.foreground),
                  onPressed: () => setState(() {
                    _selectedDate = _selectedDate.add(const Duration(days: 7));
                  }),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 64,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: _weekDays.length,
              itemBuilder: (context, index) {
                final day = _weekDays[index];
                final isSelected = day.day == _selectedDate.day &&
                    day.month == _selectedDate.month &&
                    day.year == _selectedDate.year;
                final isToday = day.day == 12 && day.month == 3 && day.year == 2026;
                return GestureDetector(
                  onTap: () => setState(() => _selectedDate = day),
                  child: Container(
                    width: 48,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.primary : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                      border: isToday && !isSelected
                          ? Border.all(color: AppColors.primary, width: 1.5)
                          : null,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _dayAbbrev(day.weekday),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: isSelected ? AppColors.primaryForeground : AppColors.mutedForeground,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${day.day}',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: isSelected ? AppColors.primaryForeground : AppColors.foreground,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegend() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          _legendItem(AppColors.success.withValues(alpha: 0.15), 'Booked'),
          const SizedBox(width: 16),
          _legendItem(AppColors.warning.withValues(alpha: 0.15), 'Pending'),
          const SizedBox(width: 16),
          _legendItem(AppColors.muted, 'Blocked'),
          const SizedBox(width: 16),
          _legendItem(AppColors.card, 'Available'),
        ],
      ),
    );
  }

  Widget _legendItem(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
            border: Border.all(color: AppColors.border, width: 0.5),
          ),
        ),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 11, color: AppColors.mutedForeground)),
      ],
    );
  }

  Widget _buildTimeGrid() {
    return SingleChildScrollView(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowColor: WidgetStateProperty.all(AppColors.card),
          columnSpacing: 0,
          horizontalMargin: 0,
          headingRowHeight: 40,
          dataRowMinHeight: 52,
          dataRowMaxHeight: 52,
          border: TableBorder.all(color: AppColors.border, width: 0.5),
          columns: [
            const DataColumn(
              label: SizedBox(
                width: 60,
                child: Center(
                  child: Text('Time', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.mutedForeground)),
                ),
              ),
            ),
            ..._courts.map((c) => DataColumn(
              label: SizedBox(
                width: 100,
                child: Center(
                  child: Text(c, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.foreground)),
                ),
              ),
            )),
          ],
          rows: List.generate(_timeSlots.length, (timeIdx) {
            return DataRow(
              cells: [
                DataCell(
                  SizedBox(
                    width: 60,
                    child: Center(
                      child: Text(
                        _timeSlots[timeIdx],
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.mutedForeground),
                      ),
                    ),
                  ),
                ),
                ...List.generate(_courts.length, (courtIdx) {
                  final key = '$courtIdx-$timeIdx';
                  final slot = _slots[key];
                  return DataCell(
                    GestureDetector(
                      onTap: () => _showSlotDetail(courtIdx, timeIdx, slot),
                      child: Container(
                        width: 100,
                        height: 52,
                        color: _slotColor(slot),
                        child: slot != null && slot.status != 'BLOCKED'
                            ? Center(
                                child: Text(
                                  slot.memberName,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w500,
                                    color: slot.status == 'PENDING' ? AppColors.warning : AppColors.success,
                                  ),
                                  textAlign: TextAlign.center,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              )
                            : slot?.status == 'BLOCKED'
                                ? const Center(
                                    child: Icon(Icons.block, size: 16, color: AppColors.mutedForeground),
                                  )
                                : null,
                      ),
                    ),
                  );
                }),
              ],
            );
          }),
        ),
      ),
    );
  }

  Color _slotColor(_SlotStatus? slot) {
    if (slot == null) return AppColors.card;
    return switch (slot.status) {
      'CONFIRMED' => AppColors.success.withValues(alpha: 0.12),
      'PENDING' => AppColors.warning.withValues(alpha: 0.12),
      'BLOCKED' => AppColors.muted,
      _ => AppColors.card,
    };
  }

  void _showSlotDetail(int courtIdx, int timeIdx, _SlotStatus? slot) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.muted,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                '${_courts[courtIdx]} - ${_timeSlots[timeIdx]}',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.foreground),
              ),
              const SizedBox(height: 4),
              Text(
                _formatFullDate(_selectedDate),
                style: const TextStyle(fontSize: 13, color: AppColors.mutedForeground),
              ),
              const SizedBox(height: 16),
              const Divider(color: AppColors.border),
              const SizedBox(height: 12),
              if (slot != null) ...[
                _detailRow('Status', slot.status),
                if (slot.status != 'BLOCKED') _detailRow('Member', slot.memberName),
                if (slot.status != 'BLOCKED') _detailRow('Duration', '1 hour'),
                if (slot.status != 'BLOCKED') _detailRow('Amount', 'ETB 200'),
              ] else ...[
                const Text(
                  'This slot is available for booking.',
                  style: TextStyle(fontSize: 14, color: AppColors.mutedForeground),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.primaryForeground,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Text('Create Booking'),
                  ),
                ),
              ],
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 13, color: AppColors.mutedForeground)),
          Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.foreground)),
        ],
      ),
    );
  }

  String _dayAbbrev(int weekday) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[weekday - 1];
  }

  String _formatMonthYear(DateTime d) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${months[d.month - 1]} ${d.year}';
  }

  String _formatFullDate(DateTime d) {
    const months = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
    const days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    return '${days[d.weekday - 1]}, ${months[d.month - 1]} ${d.day}, ${d.year}';
  }
}

class _SlotStatus {
  final String memberName;
  final String status;
  const _SlotStatus(this.memberName, this.status);
}
