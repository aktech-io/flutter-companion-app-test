import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../../../core/widgets/error_view.dart';
import '../../data/notifications_service.dart';
import '../../domain/models/notification_models.dart';

final _notifSettingsServiceProvider =
    Provider((ref) => NotificationsService());

final _notifPrefsProvider =
    FutureProvider.autoDispose<NotificationPreferences>((ref) async {
  final service = ref.read(_notifSettingsServiceProvider);
  return service.getPreferences();
});

class NotificationSettingsScreen extends ConsumerStatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  ConsumerState<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends ConsumerState<NotificationSettingsScreen> {
  static const _navy = Color(0xFF1B3A5C);
  static const _amber = Color(0xFFE8A020);

  NotificationPreferences? _prefs;
  bool _saving = false;

  Future<void> _savePreferences() async {
    if (_prefs == null || _saving) return;
    setState(() => _saving = true);
    try {
      await ref
          .read(_notifSettingsServiceProvider)
          .updatePreferences(_prefs!);
    } catch (_) {
      // silently fail — user sees toggle revert on next load
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _toggle(NotificationPreferences Function(NotificationPreferences) updater) {
    if (_prefs == null) return;
    setState(() => _prefs = updater(_prefs!));
    _savePreferences();
  }

  @override
  Widget build(BuildContext context) {
    final prefsAsync = ref.watch(_notifPrefsProvider);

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
          'Notification Settings',
          style: GoogleFonts.montserrat(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: _navy,
          ),
        ),
      ),
      body: prefsAsync.when(
        loading: () => const LoadingIndicator(message: 'Loading preferences...'),
        error: (error, _) => ErrorView(
          message: error.toString(),
          onRetry: () => ref.invalidate(_notifPrefsProvider),
        ),
        data: (prefs) {
          _prefs ??= prefs;
          return _buildSettings();
        },
      ),
    );
  }

  Widget _buildSettings() {
    final p = _prefs!;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Booking Updates
          _sectionHeader('Booking Updates'),
          _settingsCard([
            _switchTile(
              'Booking Confirmation',
              p.bookingConfirm,
              (v) => _toggle((p) => p.copyWith(bookingConfirm: v)),
            ),
            _switchTile(
              'Booking Reminders',
              p.reminder1hr || p.reminder24hr,
              (v) => _toggle(
                  (p) => p.copyWith(reminder1hr: v, reminder24hr: v)),
            ),
            _switchTile(
              'Cancellation Alerts',
              p.cancellationAlert,
              (v) => _toggle((p) => p.copyWith(cancellationAlert: v)),
            ),
          ]),

          const SizedBox(height: 20),

          // Advance Reminders
          _sectionHeader('Reminders - Advance Notice'),
          _settingsCard([
            _switchTile(
              '24 hours before',
              p.reminder24hr,
              (v) => _toggle((p) => p.copyWith(reminder24hr: v)),
            ),
            _switchTile(
              '1 hour before',
              p.reminder1hr,
              (v) => _toggle((p) => p.copyWith(reminder1hr: v)),
            ),
            _switchTile(
              '15 minutes before',
              p.reminder15min,
              (v) => _toggle((p) => p.copyWith(reminder15min: v)),
            ),
          ]),

          const SizedBox(height: 20),

          // Channels
          _sectionHeader('Channels'),
          _settingsCard([
            _switchTile(
              'Push Notifications',
              p.pushEnabled,
              (v) => _toggle((p) => p.copyWith(pushEnabled: v)),
            ),
            _switchTile(
              'SMS Alerts',
              p.smsEnabled,
              (v) => _toggle((p) => p.copyWith(smsEnabled: v)),
            ),
            _switchTile(
              'Email Notifications',
              p.emailEnabled,
              (v) => _toggle((p) => p.copyWith(emailEnabled: v)),
            ),
          ]),

          const SizedBox(height: 20),

          // Club Updates
          _sectionHeader('Club Updates'),
          _settingsCard([
            _switchTile(
              'ALPA Announcements',
              p.clubAnnouncements,
              (v) => _toggle((p) => p.copyWith(clubAnnouncements: v)),
            ),
            _switchTile(
              'Court Status Alerts',
              p.courtStatusAlerts,
              (v) => _toggle((p) => p.copyWith(courtStatusAlerts: v)),
            ),
          ]),

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _sectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title.toUpperCase(),
        style: GoogleFonts.montserrat(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: AppColors.mutedForeground,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _settingsCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }

  Widget _switchTile(
    String label,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppColors.border, width: 0.5),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: GoogleFonts.dmSans(
                fontSize: 14,
                color: AppColors.foreground,
              ),
            ),
          ),
          SizedBox(
            width: 51,
            height: 31,
            child: Switch.adaptive(
              value: value,
              onChanged: onChanged,
              activeColor: _amber,
              activeTrackColor: _amber.withValues(alpha: 0.4),
              inactiveThumbColor: Colors.white,
              inactiveTrackColor: AppColors.border,
            ),
          ),
        ],
      ),
    );
  }
}
