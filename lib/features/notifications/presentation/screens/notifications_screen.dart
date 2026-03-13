import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../../../core/widgets/error_view.dart';
import '../../domain/models/notification_models.dart';
import '../providers/notifications_provider.dart';

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200) {
        ref.read(notificationsListProvider.notifier).loadMore();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(notificationsListProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Notifications'),
        backgroundColor: AppColors.card,
        foregroundColor: AppColors.foreground,
        elevation: 0,
        actions: [
          TextButton(
            onPressed: () {
              ref.read(notificationsListProvider.notifier).markAllRead();
            },
            child: const Text('Mark all read',
                style: TextStyle(fontSize: 12)),
          ),
        ],
      ),
      body: _buildBody(state),
    );
  }

  Widget _buildBody(NotificationsListState state) {
    if (state.isLoading && state.items.isEmpty) {
      return const LoadingIndicator();
    }
    if (state.error != null && state.items.isEmpty) {
      return ErrorView(
        message: state.error!,
        onRetry: () =>
            ref.read(notificationsListProvider.notifier).load(),
      );
    }
    if (state.items.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.notifications_none,
                size: 48, color: AppColors.mutedForeground),
            SizedBox(height: 12),
            Text('No notifications',
                style: TextStyle(color: AppColors.mutedForeground)),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () =>
          ref.read(notificationsListProvider.notifier).load(),
      child: ListView.separated(
        controller: _scrollController,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount:
            state.items.length + (state.meta?.hasNext == true ? 1 : 0),
        separatorBuilder: (_, __) => const SizedBox(height: 4),
        itemBuilder: (context, index) {
          if (index >= state.items.length) {
            return const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          return _buildNotificationTile(state.items[index]);
        },
      ),
    );
  }

  Widget _buildNotificationTile(NotificationResponse notification) {
    final isUnread = !notification.isRead;
    return Card(
      elevation: 0,
      color: isUnread
          ? AppColors.primary.withValues(alpha: 0.05)
          : AppColors.card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: ListTile(
        leading: CircleAvatar(
          radius: 18,
          backgroundColor: _typeColor(notification.type)
              .withValues(alpha: 0.15),
          child: Icon(
            _typeIcon(notification.type),
            size: 18,
            color: _typeColor(notification.type),
          ),
        ),
        title: Text(
          notification.title.isNotEmpty
              ? notification.title
              : _typeLabel(notification.type),
          style: TextStyle(
            fontSize: 13,
            fontWeight: isUnread ? FontWeight.w600 : FontWeight.w400,
            color: AppColors.foreground,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(notification.body,
                style: const TextStyle(
                    fontSize: 12, color: AppColors.mutedForeground),
                maxLines: 2,
                overflow: TextOverflow.ellipsis),
            const SizedBox(height: 4),
            Text(_formatTime(notification.createdAt),
                style: const TextStyle(
                    fontSize: 10, color: AppColors.mutedForeground)),
          ],
        ),
        trailing: isUnread
            ? Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
              )
            : null,
        onTap: () {
          if (isUnread) {
            ref
                .read(notificationsListProvider.notifier)
                .markRead(notification.id);
          }
        },
      ),
    );
  }

  IconData _typeIcon(String type) {
    if (type.contains('booking')) return Icons.book_online;
    if (type.contains('reminder')) return Icons.alarm;
    if (type.contains('payment') || type.contains('refund')) {
      return Icons.payment;
    }
    if (type.contains('cancellation')) return Icons.cancel;
    if (type.contains('announcement')) return Icons.campaign;
    if (type.contains('court')) return Icons.sports_tennis;
    return Icons.notifications;
  }

  Color _typeColor(String type) {
    if (type.contains('cancellation') || type.contains('refund')) {
      return AppColors.destructive;
    }
    if (type.contains('reminder')) return AppColors.warning;
    if (type.contains('booking') || type.contains('payment')) {
      return AppColors.success;
    }
    return AppColors.primary;
  }

  String _typeLabel(String type) {
    return type
        .replaceAll('_', ' ')
        .split(' ')
        .map((w) => w.isNotEmpty
            ? '${w[0].toUpperCase()}${w.substring(1)}'
            : '')
        .join(' ');
  }

  String _formatTime(String iso) {
    try {
      final dt = DateTime.parse(iso);
      final now = DateTime.now();
      final diff = now.difference(dt);
      if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
      if (diff.inHours < 24) return '${diff.inHours}h ago';
      if (diff.inDays < 7) return '${diff.inDays}d ago';
      return DateFormat('MMM d').format(dt);
    } catch (_) {
      return iso;
    }
  }
}
