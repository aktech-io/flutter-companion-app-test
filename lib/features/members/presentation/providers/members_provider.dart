import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/members_service.dart';
import '../../domain/models/member_models.dart';
import '../../../../core/network/api_response.dart';

final membersServiceProvider = Provider((ref) => MembersService());

class MembersListState {
  final List<AdminMemberResponse> members;
  final PaginationMeta? meta;
  final bool isLoading;
  final String? error;
  final String? statusFilter;
  final String? searchQuery;

  const MembersListState({
    this.members = const [],
    this.meta,
    this.isLoading = false,
    this.error,
    this.statusFilter,
    this.searchQuery,
  });
}

class MembersListNotifier extends StateNotifier<MembersListState> {
  final MembersService _service;

  MembersListNotifier(this._service) : super(const MembersListState()) {
    load();
  }

  Future<void> load({int page = 1}) async {
    state = MembersListState(
      members: page == 1 ? [] : state.members,
      meta: state.meta,
      isLoading: true,
      statusFilter: state.statusFilter,
      searchQuery: state.searchQuery,
    );
    try {
      final result = await _service.listMembers(
        status: state.statusFilter,
        search: state.searchQuery,
        page: page,
      );
      state = MembersListState(
        members: page == 1
            ? result.data
            : [...state.members, ...result.data],
        meta: result.meta,
        statusFilter: state.statusFilter,
        searchQuery: state.searchQuery,
      );
    } catch (e) {
      state = MembersListState(
        members: state.members,
        error: e.toString(),
        statusFilter: state.statusFilter,
        searchQuery: state.searchQuery,
      );
    }
  }

  Future<void> loadMore() async {
    if (state.meta?.hasNext != true || state.isLoading) return;
    await load(page: (state.meta?.page ?? 0) + 1);
  }

  void setFilter(String? status) {
    state = MembersListState(
      statusFilter: status,
      searchQuery: state.searchQuery,
    );
    load();
  }

  void setSearch(String query) {
    state = MembersListState(
      statusFilter: state.statusFilter,
      searchQuery: query.isEmpty ? null : query,
    );
    load();
  }

  Future<void> refresh() => load();
}

final membersListProvider =
    StateNotifierProvider<MembersListNotifier, MembersListState>((ref) {
  return MembersListNotifier(ref.read(membersServiceProvider));
});
