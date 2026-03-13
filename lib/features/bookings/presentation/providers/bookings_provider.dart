import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../bookings/data/bookings_service.dart';
import '../../../bookings/domain/models/booking_models.dart';
import '../../../../core/network/api_response.dart';

final bookingsServiceProvider = Provider((ref) => BookingsService());

/// Paginated bookings list state
class BookingsListState {
  final List<BookingResponse> bookings;
  final PaginationMeta? meta;
  final bool isLoading;
  final String? error;
  final String? statusFilter;

  const BookingsListState({
    this.bookings = const [],
    this.meta,
    this.isLoading = false,
    this.error,
    this.statusFilter,
  });

  BookingsListState copyWith({
    List<BookingResponse>? bookings,
    PaginationMeta? meta,
    bool? isLoading,
    String? error,
    String? statusFilter,
    bool clearError = false,
    bool clearMeta = false,
  }) {
    return BookingsListState(
      bookings: bookings ?? this.bookings,
      meta: clearMeta ? null : (meta ?? this.meta),
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      statusFilter: statusFilter ?? this.statusFilter,
    );
  }
}

class BookingsListNotifier extends StateNotifier<BookingsListState> {
  final BookingsService _service;

  BookingsListNotifier(this._service) : super(const BookingsListState()) {
    loadBookings();
  }

  Future<void> loadBookings({int page = 1}) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final result = await _service.listMyBookings(
        status: state.statusFilter,
        page: page,
      );
      state = state.copyWith(
        bookings: page == 1
            ? result.data
            : [...state.bookings, ...result.data],
        meta: result.meta,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> loadMore() async {
    if (state.meta?.hasNext != true || state.isLoading) return;
    await loadBookings(page: (state.meta?.page ?? 0) + 1);
  }

  void setFilter(String? status) {
    state = BookingsListState(statusFilter: status);
    loadBookings();
  }

  Future<void> refresh() async {
    state = state.copyWith(isLoading: true, clearError: true, clearMeta: true);
    await loadBookings();
  }
}

final bookingsListProvider =
    StateNotifierProvider<BookingsListNotifier, BookingsListState>((ref) {
  return BookingsListNotifier(ref.read(bookingsServiceProvider));
});

/// Bookings for a specific date (used by calendar screen)
final bookingsByDateProvider =
    FutureProvider.family<List<BookingResponse>, String>((ref, date) async {
  final service = ref.read(bookingsServiceProvider);
  final result = await service.listMyBookings(date: date, limit: 50);
  return result.data;
});

/// Single booking detail
final bookingDetailProvider =
    FutureProvider.family<BookingDetailResponse, String>((ref, id) async {
  final service = ref.read(bookingsServiceProvider);
  return service.getBooking(id);
});
