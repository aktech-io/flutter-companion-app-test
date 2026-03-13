import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../../../core/widgets/error_view.dart';
import '../../data/notifications_service.dart';
import '../../domain/models/notification_models.dart';

final _notificationsServiceProvider =
    Provider((ref) => NotificationsService());

final _notificationsProvider = FutureProvider.autoDispose<
    List<NotificationResponse>>((ref) async {
  final service = ref.read(_notificationsServiceProvider);
  final result = await service.listNotifications();
  return result.data;
});

class NotificationInboxScreen extends ConsumerStatefulWidget {
  const NotificationInboxScreen({super.key});

  @override
  ConsumerState<NotificationInboxScreen> createState() =>
      _NotificationInboxScreenState();
}

class _NotificationInboxScreenState
    extends ConsumerState<NotificationInboxScreen> {
  static const _navy = Color(0xFF1B3A5C);
  static const _amber = Color(0xFFE8A020);
  static const _green = Color(0xFF16A34A);

  static const _filterTabs = ['All', 'Bookings', 'Payments', 'Club'];

  String _selectedFilter = 'All';
  final Set<String> _locallyRead = {};
  final Set<String> _dismissed = {};

  Color _typeColor(String type) {
    switch (type.toLowerCase()) {
      case 'booking':
      case 'booking_confirmation':
      case 'booking_reminder':
      case 'booking_cancellation':
        return AppColors.secondary;
      case 'payment':
      case 'payment_receipt':
      case 'payment_refund':
        return _green;
      case 'club':
      case 'announcement':
      case 'court_status':
        return _amber;
      default:
        return AppColors.mutedForeground;
    }
  }

  IconData _typeIcon(String type) {
    switch (type.toLowerCase()) {
      case 'booking':
      case 'booking_confirmation':
      case 'booking_reminder':
      case 'booking_cancellation':
        return Icons.sports_tennis;
      case 'payment':
      case 'payment_receipt':
      case 'payment_refund':
        return Icons.credit_card;
      case 'club':
      case 'announcement':
      case 'court_status':
        return Icons.campaign;
      default:
        return Icons.notifications;
    }
  }

  String _typeCategory(String type) {
    final t = type.toLowerCase();
    if (t.contains('booking')) return 'Bookings';
    if (t.contains('payment')) return 'Payments';
    if (t.contains('club') || t.contains('announcement') || t.contains('court_status')) {
      return 'Club';
    }
    return 'All';
  }

  List<NotificationResponse> _applyFilter(List<NotificationResponse> items) {
    final visible =
        items.where((n) => !_dismissed.contains(n.id)).toList();
    if (_selectedFilter == 'All') return visible;
    return visible
        .where((n) => _typeCategory(n.type) == _selectedFilter)
        .toList();
  }

  String _formatTime(String isoDate) {
    try {
      final dt = DateTime.parse(isoDate);
      final now = DateTime.now();
      final diff = now.difference(dt);
      if (diff.inMinutes < 1) return 'Just now';
      if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
      if (diff.inHours < 24) return '${diff.inHours}h ago';
      if (diff.inDays < 7) return '${diff.inDays}d ago';
      return DateFormat('MMM d').format(dt);
    } catch (_) {
      return isoDate;
    }
  }

  Future<void> _markRead(String id) async {
    setState(() => _locallyRead.add(id));
    try {
      await ref.read(_notificationsServiceProvider).markRead(id);
    } catch (_) {
      // silently fail
    }
  }

  Future<void> _markAllRead() async {
    try {
      await ref.read(_notificationsServiceProvider).markAllRead();
      ref.invalidate(_notificationsProvider);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to mark all as read')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final notificationsAsync = ref.watch(_notificationsProvider);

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
          'Notifications',
          style: GoogleFonts.montserrat(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: _navy,
          ),
        ),
        actions: [
          TextButton(
            onPressed: _markAllRead,
            child: Text(
              'Mark all read',
              style: GoogleFonts.dmSans(
                fontSize: 13,
                color: AppColors.secondary,
              ),
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(44),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _filterTabs.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final tab = _filterTabs[index];
                  final selected = _selectedFilter == tab;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedFilter = tab),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: selected ? _amber : Colors.transparent,
                        borderRadius: BorderRadius.circular(18),
                        border: selected
                            ? null
                            : Border.all(color: AppColors.mutedForeground),
                      ),
                      child: Text(
                        tab,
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
          ),
        ),
      ),
      body: notificationsAsync.when(
        loading: () =>
            const LoadingIndicator(message: 'Loading notifications...'),
        error: (error, _) => ErrorView(
          message: error.toString(),
          onRetry: () => ref.invalidate(_notificationsProvider),
        ),
        data: (notifications) {
          final filtered = _applyFilter(notifications);
          if (filtered.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.notifications_off_outlined,
                      size: 48, color: AppColors.mutedForeground),
                  const SizedBox(height: 12),
                  Text(
                    'No notifications',
                    style: GoogleFonts.dmSans(
                      fontSize: 14,
                      color: AppColors.mutedForeground,
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(_notificationsProvider),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: filtered.length,
              itemBuilder: (context, index) {
                final n = filtered[index];
                final isUnread = !n.isRead && !_locallyRead.contains(n.id);
                final color = _typeColor(n.type);
                final icon = _typeIcon(n.type);

                return Dismissible(
                  key: Key(n.id),
                  direction: DismissDirection.endToStart,
                  onDismissed: (_) {
                    setState(() => _dismissed.add(n.id));
                    _markRead(n.id);
                  },
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: AppColors.destructive,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  child: GestureDetector(
                    onTap: () {
                      if (isUnread) _markRead(n.id);
                    },
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isUnread
                            ? AppColors.secondary.withValues(alpha: 0.04)
                            : AppColors.card,
                        borderRadius: BorderRadius.circular(12),
                        border: isUnread
                            ? Border(
                                left: BorderSide(color: _amber, width: 3))
                            : null,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.06),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: color.withValues(alpha: 0.15),
                            ),
                            child: Icon(icon, size: 18, color: color),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        n.title,
                                        style: GoogleFonts.dmSans(
                                          fontSize: 14,
                                          fontWeight: isUnread
                                              ? FontWeight.w700
                                              : FontWeight.w400,
                                          color: isUnread
                                              ? _navy
                                              : AppColors.mutedForeground,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      _formatTime(n.createdAt),
                                      style: GoogleFonts.dmSans(
                                        fontSize: 11,
                                        color: AppColors.mutedForeground,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  n.body,
                                  style: GoogleFonts.dmSans(
                                    fontSize: 13,
                                    color: isUnread
                                        ? AppColors.foreground
                                        : AppColors.mutedForeground,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
