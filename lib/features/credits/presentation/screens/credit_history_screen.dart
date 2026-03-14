import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../data/credit_models.dart';
import '../providers/credits_provider.dart';

const _navy = Color(0xFF1B3A5C);
const _amber = Color(0xFFE8A020);
const _green = Color(0xFF16A34A);
const _red = Color(0xFFDC2626);

class CreditHistoryScreen extends ConsumerWidget {
  const CreditHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final walletAsync = ref.watch(creditBalanceProvider);
    final txAsync = ref.watch(creditTransactionsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.card,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: _navy),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Credit History',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: _navy,
          ),
        ),
      ),
      body: RefreshIndicator(
        color: _amber,
        onRefresh: () async {
          ref.invalidate(creditBalanceProvider);
          ref.invalidate(creditTransactionsProvider);
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Credit balance summary card
            walletAsync.when(
              loading: () => _balanceCardLoading(),
              error: (e, _) => _balanceCardError(e.toString()),
              data: (credits) => _balanceCard(credits),
            ),
            const SizedBox(height: 20),

            // Transactions
            Text(
              'TRANSACTIONS',
              style: GoogleFonts.montserrat(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.mutedForeground,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 12),
            txAsync.when(
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: CircularProgressIndicator(color: _amber),
                ),
              ),
              error: (e, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Text(
                    'Failed to load transactions: $e',
                    style: const TextStyle(color: AppColors.mutedForeground),
                  ),
                ),
              ),
              data: (transactions) {
                if (transactions.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        children: [
                          Icon(Icons.receipt_long,
                              size: 48,
                              color: _navy.withValues(alpha: 0.3)),
                          const SizedBox(height: 12),
                          Text(
                            'No transactions yet',
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              color: AppColors.mutedForeground,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return Column(
                  children: transactions
                      .map((tx) => _transactionCard(tx))
                      .toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _balanceCard(CreditBalanceResponse credits) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_navy, Color(0xFF2A5080)],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.monetization_on,
                  color: _amber, size: 20),
              const SizedBox(width: 8),
              Text(
                'Booking Credits',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'ETB ${credits.creditBalance}',
            style: GoogleFonts.sora(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: _amber,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _creditStat(
                  'Total Credited',
                  'ETB ${credits.totalCredited}',
                  _green,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _creditStat(
                  'Total Debited',
                  'ETB ${credits.totalDebited}',
                  _red,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _creditStat(String label, String value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(fontSize: 11, color: Colors.white54),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: GoogleFonts.sora(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _balanceCardLoading() {
    return Container(
      width: double.infinity,
      height: 140,
      decoration: BoxDecoration(
        color: _navy,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Center(
        child: CircularProgressIndicator(color: _amber),
      ),
    );
  }

  Widget _balanceCardError(String error) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _navy,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        'Could not load credits',
        style: GoogleFonts.inter(fontSize: 14, color: Colors.white70),
      ),
    );
  }

  Widget _transactionCard(CreditTransaction tx) {
    final isCredit = tx.isCredit;
    final amountVal = double.tryParse(tx.amount) ?? 0;
    final amountStr = isCredit
        ? '+ETB ${amountVal.toStringAsFixed(2)}'
        : '-ETB ${amountVal.abs().toStringAsFixed(2)}';

    IconData icon;
    Color iconColor;
    switch (tx.txType) {
      case CreditTxType.refund:
        icon = Icons.undo;
        iconColor = _green;
        break;
      case CreditTxType.bookingPayment:
        icon = Icons.sports_tennis;
        iconColor = _red;
        break;
      case CreditTxType.adminAdjustment:
        icon = Icons.settings;
        iconColor = const Color(0xFF2563EB);
        break;
      case CreditTxType.expiry:
        icon = Icons.timer_off;
        iconColor = AppColors.mutedForeground;
        break;
    }

    String dateStr;
    try {
      final dt = DateTime.parse(tx.createdAt);
      dateStr = DateFormat('d MMM yyyy, h:mm a').format(dt);
    } catch (_) {
      dateStr = tx.createdAt;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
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
                  tx.description,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppColors.foreground,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  dateStr,
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: AppColors.mutedForeground,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                amountStr,
                style: GoogleFonts.sora(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: isCredit ? _green : _red,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Bal: ETB ${tx.balanceAfter}',
                style: GoogleFonts.inter(
                  fontSize: 11,
                  color: AppColors.mutedForeground,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
