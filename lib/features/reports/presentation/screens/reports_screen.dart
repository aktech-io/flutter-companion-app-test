import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/kpi_card.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final List<String> _tabs = ['Revenue', 'Bookings', 'Courts', 'Members', 'Payments'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
    _tabController.addListener(() => setState(() {}));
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
        title: const Text('Reports'),
        backgroundColor: AppColors.card,
        foregroundColor: AppColors.foreground,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.download, color: AppColors.mutedForeground),
            onPressed: () {},
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.mutedForeground,
          indicatorColor: AppColors.primary,
          indicatorWeight: 3,
          labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          unselectedLabelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
          tabAlignment: TabAlignment.start,
          tabs: _tabs.map((t) => Tab(text: t)).toList(),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _revenueTab(),
          _bookingsTab(),
          _courtsTab(),
          _membersTab(),
          _paymentsTab(),
        ],
      ),
    );
  }

  Widget _revenueTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _chartPlaceholder('Revenue Over Time', 'Monthly revenue trend'),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: KpiCard(
                title: 'Total Revenue',
                value: 'ETB 45,200',
                icon: Icons.account_balance_wallet,
                iconColor: AppColors.success,
                trend: '+18%',
                trendUp: true,
                subtitle: 'vs last month',
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: KpiCard(
                title: 'Avg per Booking',
                value: 'ETB 225',
                icon: Icons.receipt_long,
                iconColor: AppColors.info,
                trend: '+5%',
                trendUp: true,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: KpiCard(
                title: 'Refunds',
                value: 'ETB 600',
                icon: Icons.undo,
                iconColor: AppColors.destructive,
                trend: '-2%',
                trendUp: true,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _chartPlaceholder('Revenue by Payment Method', 'Telebirr vs Card'),
      ],
    );
  }

  Widget _bookingsTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _chartPlaceholder('Bookings Over Time', 'Daily booking count'),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: KpiCard(
                title: 'Total Bookings',
                value: '201',
                icon: Icons.calendar_month,
                iconColor: AppColors.primary,
                trend: '+22%',
                trendUp: true,
                subtitle: 'this month',
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: KpiCard(
                title: 'Completion Rate',
                value: '89%',
                icon: Icons.check_circle,
                iconColor: AppColors.success,
                trend: '+3%',
                trendUp: true,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: KpiCard(
                title: 'No Shows',
                value: '12',
                icon: Icons.person_off,
                iconColor: AppColors.warning,
                trend: '-8%',
                trendUp: true,
                subtitle: 'this month',
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: KpiCard(
                title: 'Cancellations',
                value: '10',
                icon: Icons.cancel,
                iconColor: AppColors.destructive,
                trend: '-5%',
                trendUp: true,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _chartPlaceholder('Peak Hours', 'Bookings by time of day'),
      ],
    );
  }

  Widget _courtsTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _chartPlaceholder('Court Utilization', 'Usage rate by court'),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: KpiCard(
                title: 'Avg Utilization',
                value: '73%',
                icon: Icons.sports_tennis,
                iconColor: AppColors.primary,
                trend: '+6%',
                trendUp: true,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: KpiCard(
                title: 'Most Popular',
                value: 'Court 1',
                icon: Icons.star,
                iconColor: AppColors.warning,
                subtitle: '82% utilization',
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        _courtUtilRow('Court 1', 0.82),
        const SizedBox(height: 8),
        _courtUtilRow('Court 2', 0.71),
        const SizedBox(height: 8),
        _courtUtilRow('Court 3', 0.65),
      ],
    );
  }

  Widget _membersTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _chartPlaceholder('Member Growth', 'New members over time'),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: KpiCard(
                title: 'Total Members',
                value: '148',
                icon: Icons.people,
                iconColor: AppColors.primary,
                trend: '+15%',
                trendUp: true,
                subtitle: 'vs last month',
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: KpiCard(
                title: 'New This Month',
                value: '12',
                icon: Icons.person_add,
                iconColor: AppColors.success,
                trend: '+4',
                trendUp: true,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: KpiCard(
                title: 'Retention Rate',
                value: '94%',
                icon: Icons.repeat,
                iconColor: AppColors.info,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: KpiCard(
                title: 'Churn',
                value: '6%',
                icon: Icons.trending_down,
                iconColor: AppColors.destructive,
                trendUp: false,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _paymentsTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _chartPlaceholder('Payment Methods', 'Distribution by method'),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: KpiCard(
                title: 'Telebirr',
                value: 'ETB 28,400',
                icon: Icons.phone_android,
                iconColor: AppColors.telebirr,
                subtitle: '63% of total',
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: KpiCard(
                title: 'Card',
                value: 'ETB 16,800',
                icon: Icons.credit_card,
                iconColor: AppColors.secondary,
                subtitle: '37% of total',
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: KpiCard(
                title: 'Success Rate',
                value: '96.5%',
                icon: Icons.verified,
                iconColor: AppColors.success,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: KpiCard(
                title: 'Avg Time',
                value: '2.3s',
                icon: Icons.timer,
                iconColor: AppColors.info,
                subtitle: 'payment processing',
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _chartPlaceholder('Daily Collection', 'Revenue collected per day'),
      ],
    );
  }

  Widget _chartPlaceholder(String title, String subtitle) {
    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 0,
      color: AppColors.card,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.foreground)),
            const SizedBox(height: 4),
            Text(subtitle, style: const TextStyle(fontSize: 12, color: AppColors.mutedForeground)),
            const SizedBox(height: 16),
            Container(
              height: 180,
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.border, width: 0.5),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.bar_chart, size: 40, color: AppColors.mutedForeground.withValues(alpha: 0.5)),
                  const SizedBox(height: 8),
                  Text(
                    'Chart placeholder',
                    style: TextStyle(fontSize: 13, color: AppColors.mutedForeground.withValues(alpha: 0.7)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _courtUtilRow(String court, double utilization) {
    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      elevation: 0,
      color: AppColors.card,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            const Icon(Icons.sports_tennis, size: 18, color: AppColors.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(court, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.foreground)),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: utilization,
                      backgroundColor: AppColors.muted,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        utilization > 0.75 ? AppColors.success : AppColors.primary,
                      ),
                      minHeight: 6,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text(
              '${(utilization * 100).toInt()}%',
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.foreground),
            ),
          ],
        ),
      ),
    );
  }
}
