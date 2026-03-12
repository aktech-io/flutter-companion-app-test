import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../../core/widgets/kpi_card.dart';

class PaymentsScreen extends StatefulWidget {
  const PaymentsScreen({super.key});

  @override
  State<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends State<PaymentsScreen> {
  final List<_MockTransaction> _transactions = [
    _MockTransaction('Abebe Kebede', 'ETB 200', 'Mar 12, 2026', 'Telebirr', 'PAID', 'Court booking - Court 1'),
    _MockTransaction('Sara Hailu', 'ETB 200', 'Mar 12, 2026', 'Card', 'PENDING', 'Court booking - Court 2'),
    _MockTransaction('Dawit Tadesse', 'ETB 300', 'Mar 12, 2026', 'Telebirr', 'PAID', 'Court booking - Court 3'),
    _MockTransaction('Meron Assefa', 'ETB 200', 'Mar 11, 2026', 'Telebirr', 'FAILED', 'Court booking - Court 1'),
    _MockTransaction('Yonas Bekele', 'ETB 500', 'Mar 11, 2026', 'Card', 'PAID', 'Membership renewal'),
    _MockTransaction('Tigist Wolde', 'ETB 200', 'Mar 10, 2026', 'Telebirr', 'PAID', 'Court booking - Court 2'),
    _MockTransaction('Henok Girma', 'ETB 1,500', 'Mar 10, 2026', 'Card', 'PAID', 'Annual membership'),
    _MockTransaction('Liya Mekonnen', 'ETB 200', 'Mar 9, 2026', 'Telebirr', 'PAID', 'Court booking - Court 1'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Payments'),
        backgroundColor: AppColors.card,
        foregroundColor: AppColors.foreground,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.download, color: AppColors.mutedForeground),
            onPressed: () {},
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Summary cards
          Row(
            children: [
              Expanded(
                child: KpiCard(
                  title: 'Total Revenue',
                  value: 'ETB 3,300',
                  icon: Icons.account_balance_wallet,
                  iconColor: AppColors.success,
                  trend: '+12%',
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
                  title: 'Pending',
                  value: 'ETB 200',
                  icon: Icons.hourglass_top,
                  iconColor: AppColors.warning,
                  subtitle: '1 transaction',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: KpiCard(
                  title: 'Failed',
                  value: 'ETB 200',
                  icon: Icons.error_outline,
                  iconColor: AppColors.destructive,
                  subtitle: '1 transaction',
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Text(
            'Recent Transactions',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.foreground),
          ),
          const SizedBox(height: 12),
          ...List.generate(_transactions.length, (index) {
            return Padding(
              padding: EdgeInsets.only(bottom: index < _transactions.length - 1 ? 8 : 0),
              child: _buildTransactionCard(_transactions[index]),
            );
          }),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildTransactionCard(_MockTransaction tx) {
    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 0,
      color: AppColors.card,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    tx.memberName,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.foreground),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                  tx.amount,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.foreground),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              tx.description,
              style: const TextStyle(fontSize: 12, color: AppColors.mutedForeground),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      tx.method == 'Telebirr' ? Icons.phone_android : Icons.credit_card,
                      size: 14,
                      color: tx.method == 'Telebirr' ? AppColors.telebirr : AppColors.secondary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      tx.method,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: tx.method == 'Telebirr' ? AppColors.telebirr : AppColors.secondary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Icon(Icons.calendar_today, size: 12, color: AppColors.mutedForeground),
                    const SizedBox(width: 4),
                    Text(tx.date, style: const TextStyle(fontSize: 12, color: AppColors.mutedForeground)),
                  ],
                ),
                StatusBadge.fromStatus(tx.status),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MockTransaction {
  final String memberName;
  final String amount;
  final String date;
  final String method;
  final String status;
  final String description;
  const _MockTransaction(this.memberName, this.amount, this.date, this.method, this.status, this.description);
}
