import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/admin_bookings_service.dart';
import '../../domain/models/booking_models.dart';
import '../../../../core/network/api_response.dart';

final adminBookingsServiceProvider =
    Provider((ref) => AdminBookingsService());

class AdminBookingsListState {
  final List<BookingResponse> bookings;
  final PaginationMeta? meta;
  final bool isLoading;
  final String? error;
  final String? statusFilter;
  final String? courtFilter;
  final String? dateFilter;
  final String? searchQuery;

  const AdminBookingsListState({
    this.bookings = const [],
    this.meta,
    this.isLoading = false,
    this.error,
    this.statusFilter,
    this.courtFilter,
    this.dateFilter,
    this.searchQuery,
  });
}

class AdminBookingsListNotifier
    extends StateNotifier<AdminBookingsListState> {
  final AdminBookingsService _service;

  AdminBookingsListNotifier(this._service)
      : super(const AdminBookingsListState()) {
    load();
  }

  Future<void> load({int page = 1}) async {
    state = AdminBookingsListState(
      bookings: page == 1 ? [] : state.bookings,
      meta: state.meta,
      isLoading: true,
      statusFilter: state.statusFilter,
      courtFilter: state.courtFilter,
      dateFilter: state.dateFilter,
      searchQuery: state.searchQuery,
    );
    try {
      final result = await _service.listBookings(
        status: state.statusFilter,
        courtId: state.courtFilter,
        date: state.dateFilter,
        search: state.searchQuery,
        page: page,
      );
      state = AdminBookingsListState(
        bookings: page == 1
            ? result.data
            : [...state.bookings, ...result.data],
        meta: result.meta,
        statusFilter: state.statusFilter,
        courtFilter: state.courtFilter,
        dateFilter: state.dateFilter,
        searchQuery: state.searchQuery,
      );
    } catch (e) {
      state = AdminBookingsListState(
        bookings: state.bookings,
        error: e.toString(),
        statusFilter: state.statusFilter,
        courtFilter: state.courtFilter,
        dateFilter: state.dateFilter,
        searchQuery: state.searchQuery,
      );
    }
  }

  Future<void> loadMore() async {
    if (state.meta?.hasNext != true || state.isLoading) return;
    await load(page: (state.meta?.page ?? 0) + 1);
  }

  void setFilter({
    String? status,
    String? courtId,
    String? date,
    String? search,
  }) {
    state = AdminBookingsListState(
      statusFilter: status,
      courtFilter: courtId,
      dateFilter: date,
      searchQuery: search,
    );
    load();
  }

  void setSearch(String query) {
    state = AdminBookingsListState(
      statusFilter: state.statusFilter,
      courtFilter: state.courtFilter,
      dateFilter: state.dateFilter,
      searchQuery: query.isEmpty ? null : query,
    );
    load();
  }

  Future<void> refresh() => load();
}

final adminBookingsListProvider = StateNotifierProvider<
    AdminBookingsListNotifier, AdminBookingsListState>((ref) {
  return AdminBookingsListNotifier(ref.read(adminBookingsServiceProvider));
});
