import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_colors.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';

class AppShell extends ConsumerWidget {
  final Widget child;

  const AppShell({super.key, required this.child});

  static const _primaryTabs = [
    _TabItem(icon: Icons.dashboard_outlined, activeIcon: Icons.dashboard, label: 'Dashboard', path: '/dashboard'),
    _TabItem(icon: Icons.calendar_today_outlined, activeIcon: Icons.calendar_today, label: 'Calendar', path: '/calendar'),
    _TabItem(icon: Icons.book_online_outlined, activeIcon: Icons.book_online, label: 'Bookings', path: '/bookings'),
    _TabItem(icon: Icons.sports_tennis_outlined, activeIcon: Icons.sports_tennis, label: 'Courts', path: '/courts'),
    _TabItem(icon: Icons.more_horiz, activeIcon: Icons.more_horiz, label: 'More', path: ''),
  ];

  static const _moreTabs = [
    _TabItem(icon: Icons.people_outline, activeIcon: Icons.people, label: 'Members', path: '/members'),
    _TabItem(icon: Icons.payment_outlined, activeIcon: Icons.payment, label: 'Payments', path: '/payments'),
    _TabItem(icon: Icons.bar_chart_outlined, activeIcon: Icons.bar_chart, label: 'Reports', path: '/reports'),
    _TabItem(icon: Icons.campaign_outlined, activeIcon: Icons.campaign, label: 'Announcements', path: '/announcements'),
    _TabItem(icon: Icons.settings_outlined, activeIcon: Icons.settings, label: 'Settings', path: '/settings'),
    _TabItem(icon: Icons.history_outlined, activeIcon: Icons.history, label: 'Audit Logs', path: '/audit-logs'),
  ];

  int _currentIndex(String location) {
    if (location.startsWith('/dashboard')) return 0;
    if (location.startsWith('/calendar')) return 1;
    if (location.startsWith('/bookings')) return 2;
    if (location.startsWith('/courts')) return 3;
    // Any "more" section page
    for (final tab in _moreTabs) {
      if (location.startsWith(tab.path)) return 4;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final location =
        GoRouterState.of(context).matchedLocation;
    final selectedIndex = _currentIndex(location);
    final auth = ref.watch(authProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(_getTitle(location)),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {},
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => context.go('/profile'),
              child: CircleAvatar(
                radius: 16,
                backgroundColor: AppColors.primary,
                child: Text(
                  (auth.user?.fullName ?? 'U')[0].toUpperCase(),
                  style: const TextStyle(
                    color: AppColors.primaryForeground,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: child,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        onTap: (index) {
          if (index == 4) {
            _showMoreMenu(context);
          } else {
            context.go(_primaryTabs[index].path);
          }
        },
        items: _primaryTabs.map((tab) {
          return BottomNavigationBarItem(
            icon: Icon(tab.icon),
            activeIcon: Icon(tab.activeIcon),
            label: tab.label,
          );
        }).toList(),
      ),
    );
  }

  String _getTitle(String location) {
    if (location.startsWith('/dashboard')) return 'Dashboard';
    if (location.startsWith('/calendar')) return 'Calendar';
    if (location.startsWith('/bookings')) return 'Bookings';
    if (location.startsWith('/courts')) return 'Courts';
    if (location.startsWith('/members')) return 'Members';
    if (location.startsWith('/payments')) return 'Payments';
    if (location.startsWith('/reports')) return 'Reports';
    if (location.startsWith('/announcements')) return 'Announcements';
    if (location.startsWith('/settings')) return 'Settings';
    if (location.startsWith('/audit-logs')) return 'Audit Logs';
    if (location.startsWith('/profile')) return 'Profile';
    return 'ALPA Tennis';
  }

  void _showMoreMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                margin: const EdgeInsets.only(top: 8),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.muted,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 8),
              ..._moreTabs.map((tab) => ListTile(
                    leading: Icon(tab.icon, color: AppColors.mutedForeground),
                    title: Text(tab.label),
                    onTap: () {
                      Navigator.pop(ctx);
                      context.go(tab.path);
                    },
                  )),
              const Divider(),
              ListTile(
                leading:
                    const Icon(Icons.logout, color: AppColors.destructive),
                title: const Text('Logout',
                    style: TextStyle(color: AppColors.destructive)),
                onTap: () {
                  Navigator.pop(ctx);
                  // Use the context that's still valid
                  ProviderScope.containerOf(context)
                      .read(authProvider.notifier)
                      .logout();
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }
}

class _TabItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final String path;

  const _TabItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.path,
  });
}
