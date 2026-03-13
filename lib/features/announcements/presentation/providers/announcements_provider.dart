import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/announcements_service.dart';
import '../../domain/models/announcement_models.dart';
import '../../../../core/network/api_response.dart';

final announcementsServiceProvider =
    Provider((ref) => AnnouncementsService());

/// Announcements list state
class AnnouncementsListState {
  final List<AnnouncementResponse> items;
  final PaginationMeta? meta;
  final bool isLoading;
  final String? error;
  final bool isAdmin;

  const AnnouncementsListState({
    this.items = const [],
    this.meta,
    this.isLoading = false,
    this.error,
    this.isAdmin = false,
  });
}

class AnnouncementsListNotifier
    extends StateNotifier<AnnouncementsListState> {
  final AnnouncementsService _service;
  final bool _isAdmin;

  AnnouncementsListNotifier(this._service, {bool isAdmin = false})
      : _isAdmin = isAdmin,
        super(const AnnouncementsListState()) {
    load();
  }

  Future<void> load({int page = 1}) async {
    state = AnnouncementsListState(
      items: page == 1 ? [] : state.items,
      meta: state.meta,
      isLoading: true,
      isAdmin: _isAdmin,
    );
    try {
      final result = _isAdmin
          ? await _service.listAdmin(page: page)
          : await _service.listPublic(page: page);
      state = AnnouncementsListState(
        items: page == 1 ? result.data : [...state.items, ...result.data],
        meta: result.meta,
        isAdmin: _isAdmin,
      );
    } catch (e) {
      state = AnnouncementsListState(
        items: state.items,
        error: e.toString(),
        isAdmin: _isAdmin,
      );
    }
  }

  Future<void> loadMore() async {
    if (state.meta?.hasNext != true || state.isLoading) return;
    await load(page: (state.meta?.page ?? 0) + 1);
  }

  Future<void> refresh() async {
    await load(page: 1);
  }
}

/// Provider for admin announcements list
final adminAnnouncementsListProvider = StateNotifierProvider<
    AnnouncementsListNotifier, AnnouncementsListState>((ref) {
  return AnnouncementsListNotifier(
    ref.read(announcementsServiceProvider),
    isAdmin: true,
  );
});

/// Provider for public (member) announcements list
final publicAnnouncementsListProvider = StateNotifierProvider<
    AnnouncementsListNotifier, AnnouncementsListState>((ref) {
  return AnnouncementsListNotifier(
    ref.read(announcementsServiceProvider),
    isAdmin: false,
  );
});
