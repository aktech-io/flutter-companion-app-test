import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/notifications_service.dart';
import '../../domain/models/notification_models.dart';
import '../../../../core/network/api_response.dart';

final notificationsServiceProvider =
    Provider((ref) => NotificationsService());

/// Unread count - polled or invalidated on demand
final unreadCountProvider = FutureProvider<int>((ref) async {
  final service = ref.read(notificationsServiceProvider);
  return service.getUnreadCount();
});

/// Notifications list state
class NotificationsListState {
  final List<NotificationResponse> items;
  final PaginationMeta? meta;
  final bool isLoading;
  final String? error;

  const NotificationsListState({
    this.items = const [],
    this.meta,
    this.isLoading = false,
    this.error,
  });
}

class NotificationsListNotifier
    extends StateNotifier<NotificationsListState> {
  final NotificationsService _service;
  final Ref _ref;

  NotificationsListNotifier(this._service, this._ref)
      : super(const NotificationsListState()) {
    load();
  }

  Future<void> load({int page = 1}) async {
    state = NotificationsListState(
      items: page == 1 ? [] : state.items,
      meta: state.meta,
      isLoading: true,
    );
    try {
      final result = await _service.listNotifications(page: page);
      state = NotificationsListState(
        items: page == 1
            ? result.data
            : [...state.items, ...result.data],
        meta: result.meta,
      );
    } catch (e) {
      state = NotificationsListState(
        items: state.items,
        error: e.toString(),
      );
    }
  }

  Future<void> loadMore() async {
    if (state.meta?.hasNext != true || state.isLoading) return;
    await load(page: (state.meta?.page ?? 0) + 1);
  }

  Future<void> markRead(String id) async {
    try {
      await _service.markRead(id);
      state = NotificationsListState(
        items: state.items
            .map((n) => n.id == id
                ? n.copyWith(
                    read: true,
                    readAt: DateTime.now().toIso8601String(),
                  )
                : n)
            .toList(),
        meta: state.meta,
      );
      _ref.invalidate(unreadCountProvider);
    } catch (_) {}
  }

  Future<void> markAllRead() async {
    try {
      await _service.markAllRead();
      state = NotificationsListState(
        items: state.items
            .map((n) => n.copyWith(
                  read: true,
                  readAt: n.readAt ?? DateTime.now().toIso8601String(),
                ))
            .toList(),
        meta: state.meta,
      );
      _ref.invalidate(unreadCountProvider);
    } catch (_) {}
  }
}

final notificationsListProvider = StateNotifierProvider<
    NotificationsListNotifier, NotificationsListState>((ref) {
  return NotificationsListNotifier(
    ref.read(notificationsServiceProvider),
    ref,
  );
});

/// Notification preferences
final notificationPreferencesProvider =
    FutureProvider<NotificationPreferences>((ref) async {
  final service = ref.read(notificationsServiceProvider);
  return service.getPreferences();
});
