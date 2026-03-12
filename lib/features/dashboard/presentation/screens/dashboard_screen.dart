import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/kpi_card.dart';
import '../../../../core/widgets/status_badge.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // KPI Grid (2x2)
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.5,
            children: const [
              KpiCard(
                title: 'Today\'s Bookings',
                value: '24',
                icon: Icons.calendar_today,
                iconColor: AppColors.secondary,
                trend: '+12%',
                subtitle: 'vs yesterday',
              ),
              KpiCard(
                title: 'Revenue (Month)',
                value: 'ETB 48,250',
                icon: Icons.payments,
                iconColor: AppColors.success,
                trend: '+8.5%',
                subtitle: 'vs last month',
              ),
              KpiCard(
                title: 'Active Members',
                value: '847',
                icon: Icons.people,
                iconColor: AppColors.info,
                trend: '+3.2%',
                subtitle: 'vs last month',
              ),
              KpiCard(
                title: 'Court Utilization',
                value: '78%',
                icon: Icons.sports_tennis,
                iconColor: AppColors.primary,
                trend: '+5%',
                subtitle: 'avg today',
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Revenue Chart
          _buildSectionTitle('Revenue Overview'),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                height: 200,
                child: LineChart(
                  LineChartData(
                    gridData: FlGridData(
                      show: true,
                      drawVerticalLine: false,
                      horizontalInterval: 10000,
                      getDrawingHorizontalLine: (value) => FlLine(
                        color: AppColors.border,
                        strokeWidth: 1,
                      ),
                    ),
                    titlesData: FlTitlesData(
                      rightTitles: const AxisTitles(),
                      topTitles: const AxisTitles(),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 42,
                          getTitlesWidget: (value, meta) => Text(
                            '${(value / 1000).toStringAsFixed(0)}k',
                            style: const TextStyle(
                              fontSize: 10,
                              color: AppColors.mutedForeground,
                            ),
                          ),
                        ),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (value, meta) {
                            const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
                            if (value.toInt() < days.length) {
                              return Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Text(
                                  days[value.toInt()],
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: AppColors.mutedForeground,
                                  ),
                                ),
                              );
                            }
                            return const SizedBox.shrink();
                          },
                        ),
                      ),
                    ),
                    borderData: FlBorderData(show: false),
                    lineBarsData: [
                      LineChartBarData(
                        spots: const [
                          FlSpot(0, 12000),
                          FlSpot(1, 18000),
                          FlSpot(2, 15000),
                          FlSpot(3, 22000),
                          FlSpot(4, 28000),
                          FlSpot(5, 35000),
                          FlSpot(6, 24000),
                        ],
                        isCurved: true,
                        color: AppColors.primary,
                        barWidth: 3,
                        dotData: const FlDotData(show: false),
                        belowBarData: BarAreaData(
                          show: true,
                          color: AppColors.primary.withValues(alpha: 0.1),
                        ),
                      ),
                    ],
                    minY: 0,
                    maxY: 40000,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Recent Bookings
          _buildSectionTitle('Recent Bookings'),
          const SizedBox(height: 8),
          ..._mockRecentBookings.map((b) => _buildBookingCard(b)),
          const SizedBox(height: 20),

          // Court Status
          _buildSectionTitle('Court Status'),
          const SizedBox(height: 8),
          ..._mockCourtStatus.map((c) => _buildCourtStatusCard(c)),
          const SizedBox(height: 20),

          // Alerts
          _buildSectionTitle('Alerts'),
          const SizedBox(height: 8),
          ..._mockAlerts.map((a) => _buildAlertCard(a)),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontFamily: 'Sora',
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: AppColors.foreground,
      ),
    );
  }

  Widget _buildBookingCard(_MockBooking b) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppColors.secondary.withValues(alpha: 0.1),
          child: Text(
            b.name[0],
            style: const TextStyle(
              color: AppColors.secondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        title: Text(b.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        subtitle: Text('${b.court} • ${b.time}',
            style: const TextStyle(fontSize: 12, color: AppColors.mutedForeground)),
        trailing: StatusBadge.fromStatus(b.status),
      ),
    );
  }

  Widget _buildCourtStatusCard(_MockCourtStatus c) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.sports_tennis, color: AppColors.primary, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(c.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                  const SizedBox(height: 2),
                  Text('${c.bookedSlots}/${c.totalSlots} slots booked',
                      style: const TextStyle(fontSize: 12, color: AppColors.mutedForeground)),
                ],
              ),
            ),
            StatusBadge.fromStatus(c.status),
          ],
        ),
      ),
    );
  }

  Widget _buildAlertCard(_MockAlert a) {
    final color = switch (a.type) {
      'warning' => AppColors.warning,
      'error' => AppColors.destructive,
      _ => AppColors.info,
    };
    final icon = switch (a.type) {
      'warning' => Icons.warning_amber,
      'error' => Icons.error_outline,
      _ => Icons.info_outline,
    };

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon, color: color),
        title: Text(a.title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
        subtitle: Text(a.message, style: const TextStyle(fontSize: 12, color: AppColors.mutedForeground)),
        trailing: Text(a.time, style: const TextStyle(fontSize: 11, color: AppColors.mutedForeground)),
      ),
    );
  }
}

class _MockBooking {
  final String name;
  final String court;
  final String time;
  final String status;
  const _MockBooking(this.name, this.court, this.time, this.status);
}

const _mockRecentBookings = [
  _MockBooking('Abebe Kebede', 'Court 1', '10:00 - 11:00', 'CONFIRMED'),
  _MockBooking('Sara Hailu', 'Court 2', '11:00 - 12:00', 'PENDING'),
  _MockBooking('Dawit Mengistu', 'Court 3', '14:00 - 15:00', 'COMPLETED'),
  _MockBooking('Tigist Alemu', 'Court 1', '16:00 - 17:00', 'CANCELLED'),
];

class _MockCourtStatus {
  final String name;
  final String status;
  final int bookedSlots;
  final int totalSlots;
  const _MockCourtStatus(this.name, this.status, this.bookedSlots, this.totalSlots);
}

const _mockCourtStatus = [
  _MockCourtStatus('Court 1 - Main', 'ACTIVE', 8, 10),
  _MockCourtStatus('Court 2 - Indoor', 'ACTIVE', 5, 10),
  _MockCourtStatus('Court 3 - Training', 'MAINTENANCE', 0, 10),
];

class _MockAlert {
  final String title;
  final String message;
  final String type;
  final String time;
  const _MockAlert(this.title, this.message, this.type, this.time);
}

const _mockAlerts = [
  _MockAlert('Court 3 Maintenance', 'Scheduled maintenance until 3 PM', 'warning', '2h ago'),
  _MockAlert('Payment Failed', 'Telebirr payment for Booking #1234 failed', 'error', '4h ago'),
  _MockAlert('New Member', '5 new member registrations pending approval', 'info', '6h ago'),
];
