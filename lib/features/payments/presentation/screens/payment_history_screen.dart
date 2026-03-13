import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../../../core/widgets/error_view.dart';
import '../../data/payments_service.dart';
import '../../domain/models/payment_models.dart';

final _paymentsServiceProvider = Provider((ref) => PaymentsService());

final _transactionsProvider =
    FutureProvider.autoDispose<List<TransactionResponse>>((ref) async {
  final service = ref.read(_paymentsServiceProvider);
  final result = await service.listMyTransactions();
  return result.data;
});

class PaymentHistoryScreen extends ConsumerStatefulWidget {
  const PaymentHistoryScreen({super.key});

  @override
  ConsumerState<PaymentHistoryScreen> createState() =>
      _PaymentHistoryScreenState();
}

class _PaymentHistoryScreenState
    extends ConsumerState<PaymentHistoryScreen> {
  static const _navy = Color(0xFF1B3A5C);
  static const _amber = Color(0xFFE8A020);
  static const _green = Color(0xFF16A34A);
  static const _red = Color(0xFFDC2626);

  static const _filters = ['All', 'Completed', 'Pending', 'Failed'];
  String _selectedFilter = 'All';

  List<TransactionResponse> _applyFilter(List<TransactionResponse> txns) {
    if (_selectedFilter == 'All') return txns;
    return txns.where((tx) {
      final s = tx.status.toLowerCase();
      switch (_selectedFilter) {
        case 'Completed':
          return s == 'confirmed' || s == 'success' || s == 'completed';
        case 'Pending':
          return s == 'pending' || s == 'initiated';
        case 'Failed':
          return s == 'failed';
        default:
          return true;
      }
    }).toList();
  }

  /// Group transactions by month-year
  Map<String, List<TransactionResponse>> _groupByMonth(
      List<TransactionResponse> txns) {
    final grouped = <String, List<TransactionResponse>>{};
    for (final tx in txns) {
      String key;
      try {
        final dt = DateTime.parse(tx.initiatedAt);
        key = DateFormat('MMMM yyyy').format(dt);
      } catch (_) {
        key = 'Unknown';
      }
      grouped.putIfAbsent(key, () => []).add(tx);
    }
    return grouped;
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'confirmed':
      case 'success':
      case 'completed':
        return _green;
      case 'refunded':
        return AppColors.secondary;
      case 'failed':
        return _red;
      case 'pending':
      case 'initiated':
        return _amber;
      default:
        return AppColors.mutedForeground;
    }
  }

  String _statusLabel(String status) {
    switch (status.toLowerCase()) {
      case 'confirmed':
      case 'completed':
        return 'Success';
      case 'initiated':
        return 'Pending';
      default:
        return status[0].toUpperCase() + status.substring(1).toLowerCase();
    }
  }

  bool _isRefund(TransactionResponse tx) {
    final refund = double.tryParse(tx.refundAmount) ?? 0;
    return refund > 0 ||
        (tx.refundStatus != null &&
            tx.refundStatus!.toLowerCase() == 'completed');
  }

  @override
  Widget build(BuildContext context) {
    final txnAsync = ref.watch(_transactionsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.card,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: _navy),
          onPressed: () => context.pop(),
        ),
        title: Text(
          'Payment History',
          style: GoogleFonts.montserrat(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: _navy,
          ),
        ),
      ),
      body: txnAsync.when(
        loading: () =>
            const LoadingIndicator(message: 'Loading transactions...'),
        error: (error, _) => ErrorView(
          message: error.toString(),
          onRetry: () => ref.invalidate(_transactionsProvider),
        ),
        data: (transactions) {
          final filtered = _applyFilter(transactions);
          final grouped = _groupByMonth(filtered);

          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(_transactionsProvider),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Filter chips
                SizedBox(
                  height: 36,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _filters.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final filter = _filters[index];
                      final selected = _selectedFilter == filter;
                      return GestureDetector(
                        onTap: () =>
                            setState(() => _selectedFilter = filter),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color:
                                selected ? _amber : Colors.transparent,
                            borderRadius: BorderRadius.circular(18),
                            border: selected
                                ? null
                                : Border.all(
                                    color: AppColors.mutedForeground),
                          ),
                          child: Text(
                            filter,
                            style: GoogleFonts.montserrat(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: selected
                                  ? Colors.white
                                  : AppColors.mutedForeground,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),

                if (filtered.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 60),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(Icons.receipt_long_outlined,
                              size: 48,
                              color: AppColors.mutedForeground),
                          const SizedBox(height: 12),
                          Text(
                            'No transactions found',
                            style: GoogleFonts.dmSans(
                              fontSize: 14,
                              color: AppColors.mutedForeground,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                // Grouped transactions
                ...grouped.entries.map((entry) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Text(
                          entry.key.toUpperCase(),
                          style: GoogleFonts.montserrat(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: _navy,
                          ),
                        ),
                      ),
                      ...entry.value.map((tx) => _buildTransactionCard(tx)),
                      const SizedBox(height: 8),
                    ],
                  );
                }),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTransactionCard(TransactionResponse tx) {
    final isRefund = _isRefund(tx);
    final isFailed = tx.status.toLowerCase() == 'failed';
    final amount = double.tryParse(tx.amount) ?? 0;
    final statusColor = _statusColor(tx.status);
    final statusText = _statusLabel(tx.status);

    String dateStr;
    try {
      final dt = DateTime.parse(tx.initiatedAt);
      dateStr = DateFormat('d MMM').format(dt);
    } catch (_) {
      dateStr = '';
    }

    final amountStr = isRefund
        ? '+${tx.refundAmount} ETB'
        : '-${amount.toStringAsFixed(0)} ETB';

    Color amountColor;
    if (isRefund) {
      amountColor = _green;
    } else if (isFailed) {
      amountColor = _red;
    } else {
      amountColor = _amber;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Telebirr icon
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.telebirr,
              ),
              child: Center(
                child: Text(
                  'T',
                  style: GoogleFonts.montserrat(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.telebirrForeground,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            // Description
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Court ${tx.courtName} ${dateStr.isNotEmpty ? "- $dateStr" : ""}',
                    style: GoogleFonts.dmSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: _navy,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isRefund ? 'Cancellation refund' : 'Ref: ${tx.bookingRef}',
                    style: GoogleFonts.dmSans(
                      fontSize: 12,
                      color: AppColors.mutedForeground,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            // Amount + status
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  amountStr,
                  style: GoogleFonts.montserrat(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: amountColor,
                    decoration:
                        isFailed ? TextDecoration.lineThrough : null,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    isRefund ? 'Refunded' : statusText,
                    style: GoogleFonts.montserrat(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: statusColor,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
