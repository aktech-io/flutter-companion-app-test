import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/payments_service.dart';
import '../../domain/models/payment_models.dart';
import '../../../../core/network/api_response.dart';

final paymentsServiceProvider = Provider((ref) => PaymentsService());

// ---------------------------------------------------------------------------
// Payments list (role-aware: admin sees AdminPaymentResponse, member sees
// TransactionResponse). We store them as PaymentResponse (shared base).
// ---------------------------------------------------------------------------

class PaymentsListState {
  final List<PaymentResponse> payments;
  final PaginationMeta? meta;
  final bool isLoading;
  final String? error;
  final String? statusFilter;
  final String? searchQuery;
  final bool isAdmin;

  const PaymentsListState({
    this.payments = const [],
    this.meta,
    this.isLoading = false,
    this.error,
    this.statusFilter,
    this.searchQuery,
    this.isAdmin = false,
  });
}

class PaymentsListNotifier extends StateNotifier<PaymentsListState> {
  final PaymentsService _service;

  PaymentsListNotifier(this._service, {bool isAdmin = false})
      : super(PaymentsListState(isAdmin: isAdmin)) {
    load();
  }

  Future<void> load({int page = 1}) async {
    state = PaymentsListState(
      payments: page == 1 ? [] : state.payments,
      meta: state.meta,
      isLoading: true,
      statusFilter: state.statusFilter,
      searchQuery: state.searchQuery,
      isAdmin: state.isAdmin,
    );
    try {
      if (state.isAdmin) {
        final result = await _service.listAdminPayments(
          status: state.statusFilter,
          search: state.searchQuery,
          page: page,
        );
        state = PaymentsListState(
          payments:
              page == 1 ? result.data : [...state.payments, ...result.data],
          meta: result.meta,
          statusFilter: state.statusFilter,
          searchQuery: state.searchQuery,
          isAdmin: state.isAdmin,
        );
      } else {
        final result = await _service.listMyTransactions(page: page);
        state = PaymentsListState(
          payments:
              page == 1 ? result.data : [...state.payments, ...result.data],
          meta: result.meta,
          statusFilter: state.statusFilter,
          searchQuery: state.searchQuery,
          isAdmin: state.isAdmin,
        );
      }
    } catch (e) {
      state = PaymentsListState(
        payments: state.payments,
        error: e.toString(),
        statusFilter: state.statusFilter,
        searchQuery: state.searchQuery,
        isAdmin: state.isAdmin,
      );
    }
  }

  Future<void> loadMore() async {
    if (state.meta?.hasNext != true || state.isLoading) return;
    await load(page: (state.meta?.page ?? 0) + 1);
  }

  void setFilter(String? status) {
    state = PaymentsListState(
      statusFilter: status,
      searchQuery: state.searchQuery,
      isAdmin: state.isAdmin,
    );
    load();
  }

  void setSearch(String query) {
    state = PaymentsListState(
      statusFilter: state.statusFilter,
      searchQuery: query.isEmpty ? null : query,
      isAdmin: state.isAdmin,
    );
    load();
  }

  Future<void> refresh() => load();
}

/// Provider family that takes [isAdmin] flag.
final paymentsListProvider = StateNotifierProvider.family<
    PaymentsListNotifier, PaymentsListState, bool>((ref, isAdmin) {
  return PaymentsListNotifier(
    ref.read(paymentsServiceProvider),
    isAdmin: isAdmin,
  );
});

/// Daily summary provider (admin only).
final dailySummaryProvider =
    FutureProvider.family<DailySummaryResponse, String?>((ref, date) async {
  final service = ref.read(paymentsServiceProvider);
  return service.getDailySummary(date: date);
});
