import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../../../core/widgets/error_view.dart';
import '../../domain/models/notification_models.dart';
import '../providers/notifications_provider.dart';

class NotificationPreferencesScreen extends ConsumerStatefulWidget {
  const NotificationPreferencesScreen({super.key});

  @override
  ConsumerState<NotificationPreferencesScreen> createState() =>
      _NotificationPreferencesScreenState();
}

class _NotificationPreferencesScreenState
    extends ConsumerState<NotificationPreferencesScreen> {
  NotificationPreferences? _prefs;
  bool _isSaving = false;

  Future<void> _save() async {
    if (_prefs == null) return;
    setState(() => _isSaving = true);
    try {
      final service = ref.read(notificationsServiceProvider);
      await service.updatePreferences(_prefs!);
      ref.invalidate(notificationPreferencesProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Preferences updated'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    }
    if (mounted) setState(() => _isSaving = false);
  }

  @override
  Widget build(BuildContext context) {
    final prefsAsync = ref.watch(notificationPreferencesProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Notification Preferences'),
        backgroundColor: AppColors.card,
        foregroundColor: AppColors.foreground,
        elevation: 0,
        actions: [
          TextButton(
            onPressed: _isSaving ? null : _save,
            child: _isSaving
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2))
                : const Text('Save'),
          ),
        ],
      ),
      body: prefsAsync.when(
        loading: () => const LoadingIndicator(),
        error: (e, _) => ErrorView(
          message: e.toString(),
          onRetry: () =>
              ref.invalidate(notificationPreferencesProvider),
        ),
        data: (prefs) {
          _prefs ??= prefs;
          return _buildForm();
        },
      ),
    );
  }

  Widget _buildForm() {
    if (_prefs == null) return const SizedBox.shrink();
    final p = _prefs!;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _sectionTitle('Channels'),
        _toggleTile('Push Notifications', p.pushEnabled, (v) {
          setState(() => _prefs = p.copyWith(pushEnabled: v));
        }),
        _toggleTile('SMS Notifications', p.smsEnabled, (v) {
          setState(() => _prefs = p.copyWith(smsEnabled: v));
        }),
        _toggleTile('Email Notifications', p.emailEnabled, (v) {
          setState(() => _prefs = p.copyWith(emailEnabled: v));
        }),
        const SizedBox(height: 16),
        _sectionTitle('Booking Alerts'),
        _toggleTile('Booking Confirmation', p.bookingConfirm, (v) {
          setState(() => _prefs = p.copyWith(bookingConfirm: v));
        }),
        _toggleTile('24-hour Reminder', p.reminder24hr, (v) {
          setState(() => _prefs = p.copyWith(reminder24hr: v));
        }),
        _toggleTile('1-hour Reminder', p.reminder1hr, (v) {
          setState(() => _prefs = p.copyWith(reminder1hr: v));
        }),
        _toggleTile('15-min Reminder', p.reminder15min, (v) {
          setState(() => _prefs = p.copyWith(reminder15min: v));
        }),
        _toggleTile('Cancellation Alerts', p.cancellationAlert, (v) {
          setState(() => _prefs = p.copyWith(cancellationAlert: v));
        }),
        const SizedBox(height: 16),
        _sectionTitle('Payment & Other'),
        _toggleTile('Payment Receipts', p.paymentReceipt, (v) {
          setState(() => _prefs = p.copyWith(paymentReceipt: v));
        }),
        _toggleTile('Refund Alerts', p.refundAlert, (v) {
          setState(() => _prefs = p.copyWith(refundAlert: v));
        }),
        _toggleTile('Club Announcements', p.clubAnnouncements, (v) {
          setState(() => _prefs = p.copyWith(clubAnnouncements: v));
        }),
        _toggleTile('Court Status Alerts', p.courtStatusAlerts, (v) {
          setState(() => _prefs = p.copyWith(courtStatusAlerts: v));
        }),
      ],
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(title,
          style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.foreground)),
    );
  }

  Widget _toggleTile(
      String title, bool value, ValueChanged<bool> onChanged) {
    return Card(
      elevation: 0,
      color: AppColors.card,
      margin: const EdgeInsets.only(bottom: 4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: SwitchListTile(
        title: Text(title, style: const TextStyle(fontSize: 14)),
        value: value,
        onChanged: onChanged,
        activeColor: AppColors.primary,
        dense: true,
      ),
    );
  }
}
