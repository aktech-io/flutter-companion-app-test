import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/status_badge.dart';

class BookingsScreen extends StatefulWidget {
  const BookingsScreen({super.key});

  @override
  State<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends State<BookingsScreen> {
  String _searchQuery = '';
  String _activeFilter = 'All';

  final List<String> _filters = ['All', 'Today', 'Upcoming', 'Needs Attention'];

  final List<_MockBooking> _bookings = [
    _MockBooking('Abebe Kebede', 'Court 1', '09:00 - 10:00', 'Mar 12, 2026', 'CONFIRMED', 'ETB 200'),
    _MockBooking('Sara Hailu', 'Court 2', '10:00 - 11:00', 'Mar 12, 2026', 'PENDING', 'ETB 200'),
    _MockBooking('Dawit Tadesse', 'Court 3', '11:00 - 12:00', 'Mar 12, 2026', 'CONFIRMED', 'ETB 300'),
    _MockBooking('Meron Assefa', 'Court 1', '14:00 - 15:00', 'Mar 12, 2026', 'NO_SHOW', 'ETB 200'),
    _MockBooking('Yonas Bekele', 'Court 2', '15:00 - 16:00', 'Mar 13, 2026', 'CONFIRMED', 'ETB 200'),
    _MockBooking('Tigist Wolde', 'Court 1', '09:00 - 10:00', 'Mar 11, 2026', 'COMPLETED', 'ETB 200'),
    _MockBooking('Henok Girma', 'Court 3', '13:00 - 14:00', 'Mar 11, 2026', 'CANCELLED', 'ETB 300'),
    _MockBooking('Liya Mekonnen', 'Court 2', '16:00 - 17:00', 'Mar 13, 2026', 'PENDING', 'ETB 200'),
  ];

  List<_MockBooking> get _filteredBookings {
    var list = _bookings;
    if (_searchQuery.isNotEmpty) {
      list = list.where((b) =>
          b.memberName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          b.court.toLowerCase().contains(_searchQuery.toLowerCase())).toList();
    }
    if (_activeFilter == 'Today') {
      list = list.where((b) => b.date == 'Mar 12, 2026').toList();
    } else if (_activeFilter == 'Upcoming') {
      list = list.where((b) => b.date == 'Mar 13, 2026').toList();
    } else if (_activeFilter == 'Needs Attention') {
      list = list.where((b) => b.status == 'PENDING' || b.status == 'NO_SHOW').toList();
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredBookings;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Bookings'),
        backgroundColor: AppColors.card,
        foregroundColor: AppColors.foreground,
        elevation: 0,
      ),
      body: Column(
        children: [
          Container(
            color: AppColors.card,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: TextField(
              onChanged: (v) => setState(() => _searchQuery = v),
              decoration: InputDecoration(
                hintText: 'Search bookings...',
                hintStyle: const TextStyle(color: AppColors.mutedForeground, fontSize: 14),
                prefixIcon: const Icon(Icons.search, color: AppColors.mutedForeground, size: 20),
                filled: true,
                fillColor: AppColors.background,
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _filters.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final f = _filters[index];
                final isActive = f == _activeFilter;
                return FilterChip(
                  label: Text(f),
                  selected: isActive,
                  onSelected: (_) => setState(() => _activeFilter = f),
                  selectedColor: AppColors.primary,
                  backgroundColor: AppColors.card,
                  labelStyle: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isActive ? AppColors.primaryForeground : AppColors.mutedForeground,
                  ),
                  side: BorderSide(color: isActive ? AppColors.primary : AppColors.border),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  showCheckmark: false,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                '${filtered.length} bookings',
                style: const TextStyle(fontSize: 12, color: AppColors.mutedForeground, fontWeight: FontWeight.w500),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: filtered.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) => _buildBookingCard(filtered[index]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBookingCard(_MockBooking booking) {
    return GestureDetector(
      onTap: () => _showBookingDetail(booking),
      child: Card(
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 0,
        color: AppColors.card,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      booking.memberName,
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.foreground),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  StatusBadge.fromStatus(booking.status),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Icon(Icons.sports_tennis, size: 14, color: AppColors.mutedForeground),
                  const SizedBox(width: 6),
                  Text(booking.court, style: const TextStyle(fontSize: 13, color: AppColors.mutedForeground)),
                  const SizedBox(width: 16),
                  const Icon(Icons.access_time, size: 14, color: AppColors.mutedForeground),
                  const SizedBox(width: 6),
                  Text(booking.time, style: const TextStyle(fontSize: 13, color: AppColors.mutedForeground)),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.calendar_today, size: 14, color: AppColors.mutedForeground),
                      const SizedBox(width: 6),
                      Text(booking.date, style: const TextStyle(fontSize: 13, color: AppColors.mutedForeground)),
                    ],
                  ),
                  Text(booking.amount, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.foreground)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showBookingDetail(_MockBooking booking) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.85,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          expand: false,
          builder: (context, scrollController) {
            return SingleChildScrollView(
              controller: scrollController,
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40, height: 4,
                      decoration: BoxDecoration(color: AppColors.muted, borderRadius: BorderRadius.circular(2)),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Booking Details', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.foreground)),
                      StatusBadge.fromStatus(booking.status),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _section('Member Information', [
                    _row('Name', booking.memberName),
                    _row('Phone', '+251 91 234 5678'),
                    _row('Email', '${booking.memberName.split(' ').first.toLowerCase()}@email.com'),
                  ]),
                  const SizedBox(height: 16),
                  _section('Booking Information', [
                    _row('Court', booking.court),
                    _row('Date', booking.date),
                    _row('Time', booking.time),
                    _row('Duration', '1 hour'),
                    _row('Booking ID', 'BK-${booking.memberName.hashCode.abs() % 10000}'),
                  ]),
                  const SizedBox(height: 16),
                  _section('Payment', [
                    _row('Amount', booking.amount),
                    _row('Method', 'Telebirr'),
                    _row('Status', 'PAID'),
                  ]),
                  const SizedBox(height: 24),
                  if (booking.status == 'PENDING' || booking.status == 'CONFIRMED') ...[
                    Row(
                      children: [
                        if (booking.status == 'PENDING')
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () => Navigator.pop(context),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.success,
                                foregroundColor: AppColors.successForeground,
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                              child: const Text('Confirm'),
                            ),
                          ),
                        if (booking.status == 'PENDING') const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(context),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.destructive,
                              side: const BorderSide(color: AppColors.destructive),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            child: const Text('Cancel Booking'),
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 16),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _section(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.foreground)),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 13, color: AppColors.mutedForeground)),
          Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.foreground)),
        ],
      ),
    );
  }
}

class _MockBooking {
  final String memberName;
  final String court;
  final String time;
  final String date;
  final String status;
  final String amount;
  const _MockBooking(this.memberName, this.court, this.time, this.date, this.status, this.amount);
}
