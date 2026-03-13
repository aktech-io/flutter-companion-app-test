import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/audit_logs_service.dart';
import '../../domain/models/audit_log_models.dart';
import '../../../../core/network/api_response.dart';

final auditLogsServiceProvider = Provider((ref) => AuditLogsService());

class AuditLogsListState {
  final List<AuditLogResponse> items;
  final PaginationMeta? meta;
  final bool isLoading;
  final String? error;
  final String? searchQuery;
  final String? actionFilter;
  final String? entityTypeFilter;
  final String? dateFrom;
  final String? dateTo;

  const AuditLogsListState({
    this.items = const [],
    this.meta,
    this.isLoading = false,
    this.error,
    this.searchQuery,
    this.actionFilter,
    this.entityTypeFilter,
    this.dateFrom,
    this.dateTo,
  });

  bool get hasNext => meta?.hasNext == true;
  int get page => meta?.page ?? 0;
}

class AuditLogsListNotifier extends StateNotifier<AuditLogsListState> {
  final AuditLogsService _service;

  AuditLogsListNotifier(this._service) : super(const AuditLogsListState()) {
    load();
  }

  Future<void> load({int page = 1}) async {
    state = AuditLogsListState(
      items: page == 1 ? [] : state.items,
      meta: state.meta,
      isLoading: true,
      searchQuery: state.searchQuery,
      actionFilter: state.actionFilter,
      entityTypeFilter: state.entityTypeFilter,
      dateFrom: state.dateFrom,
      dateTo: state.dateTo,
    );
    try {
      final result = await _service.listAuditLogs(
        search: state.searchQuery,
        action: state.actionFilter,
        entityType: state.entityTypeFilter,
        dateFrom: state.dateFrom,
        dateTo: state.dateTo,
        page: page,
      );
      state = AuditLogsListState(
        items: page == 1 ? result.data : [...state.items, ...result.data],
        meta: result.meta,
        searchQuery: state.searchQuery,
        actionFilter: state.actionFilter,
        entityTypeFilter: state.entityTypeFilter,
        dateFrom: state.dateFrom,
        dateTo: state.dateTo,
      );
    } catch (e) {
      state = AuditLogsListState(
        items: state.items,
        error: e.toString(),
        searchQuery: state.searchQuery,
        actionFilter: state.actionFilter,
        entityTypeFilter: state.entityTypeFilter,
        dateFrom: state.dateFrom,
        dateTo: state.dateTo,
      );
    }
  }

  Future<void> loadMore() async {
    if (!state.hasNext || state.isLoading) return;
    await load(page: state.page + 1);
  }

  void setSearch(String query) {
    state = AuditLogsListState(
      searchQuery: query.isEmpty ? null : query,
      actionFilter: state.actionFilter,
      entityTypeFilter: state.entityTypeFilter,
      dateFrom: state.dateFrom,
      dateTo: state.dateTo,
    );
    load();
  }

  void setDateRange(String? from, String? to) {
    state = AuditLogsListState(
      searchQuery: state.searchQuery,
      actionFilter: state.actionFilter,
      entityTypeFilter: state.entityTypeFilter,
      dateFrom: from,
      dateTo: to,
    );
    load();
  }

  Future<void> refresh() => load();
}

final auditLogsListProvider =
    StateNotifierProvider<AuditLogsListNotifier, AuditLogsListState>((ref) {
  return AuditLogsListNotifier(ref.read(auditLogsServiceProvider));
});
