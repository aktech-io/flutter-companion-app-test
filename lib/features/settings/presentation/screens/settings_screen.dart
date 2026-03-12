import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // Mock toggle states
  bool _emailNotifications = true;
  bool _smsNotifications = false;
  bool _pushNotifications = true;
  bool _autoConfirm = false;
  bool _allowGuestBooking = true;
  bool _requireDeposit = true;
  bool _twoFactorAuth = false;
  bool _maintenanceMode = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: AppColors.card,
        foregroundColor: AppColors.foreground,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSection('General', [
            _navTile('Club Information', 'Name, address, contact', Icons.business),
            _navTile('Operating Hours', 'Set daily open/close times', Icons.access_time),
            _navTile('Currency & Locale', 'ETB - Ethiopian Birr', Icons.language),
            _toggleTile('Maintenance Mode', 'Disable bookings temporarily', Icons.build, _maintenanceMode, (v) => setState(() => _maintenanceMode = v)),
          ]),
          const SizedBox(height: 12),
          _buildSection('Booking Rules', [
            _toggleTile('Auto-confirm Bookings', 'Automatically confirm new bookings', Icons.check_circle_outline, _autoConfirm, (v) => setState(() => _autoConfirm = v)),
            _toggleTile('Allow Guest Booking', 'Non-members can book courts', Icons.person_outline, _allowGuestBooking, (v) => setState(() => _allowGuestBooking = v)),
            _toggleTile('Require Deposit', 'Collect deposit at booking time', Icons.payments, _requireDeposit, (v) => setState(() => _requireDeposit = v)),
            _navTile('Cancellation Policy', '24 hours before slot time', Icons.event_busy),
            _navTile('Advance Booking Limit', 'Up to 14 days in advance', Icons.date_range),
            _navTile('Max Duration per Booking', '2 hours maximum', Icons.timer),
          ]),
          const SizedBox(height: 12),
          _buildSection('Court Configuration', [
            _navTile('Courts', '3 courts configured', Icons.sports_tennis),
            _navTile('Pricing Rules', 'Peak, off-peak, weekend rates', Icons.attach_money),
            _navTile('Blocked Time Slots', '2 recurring blocks', Icons.block),
            _navTile('Court Surfaces', 'Hard, Clay, Grass', Icons.layers),
          ]),
          const SizedBox(height: 12),
          _buildSection('Notifications', [
            _toggleTile('Email Notifications', 'Booking confirmations & reminders', Icons.email, _emailNotifications, (v) => setState(() => _emailNotifications = v)),
            _toggleTile('SMS Notifications', 'Text alerts for bookings', Icons.sms, _smsNotifications, (v) => setState(() => _smsNotifications = v)),
            _toggleTile('Push Notifications', 'In-app push alerts', Icons.notifications, _pushNotifications, (v) => setState(() => _pushNotifications = v)),
            _navTile('Notification Templates', '6 templates configured', Icons.description),
          ]),
          const SizedBox(height: 12),
          _buildSection('Security', [
            _toggleTile('Two-Factor Authentication', 'Require 2FA for admin login', Icons.security, _twoFactorAuth, (v) => setState(() => _twoFactorAuth = v)),
            _navTile('Session Timeout', '30 minutes of inactivity', Icons.lock_clock),
            _navTile('Password Policy', 'Min 8 chars, mixed case', Icons.password),
            _navTile('API Keys', '2 active keys', Icons.key),
            _navTile('Audit Log Retention', '90 days', Icons.history),
          ]),
          const SizedBox(height: 24),
          Center(
            child: Text(
              'ALPA Tennis Admin v1.0.0',
              style: TextStyle(fontSize: 12, color: AppColors.mutedForeground.withValues(alpha: 0.6)),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 0,
      color: AppColors.card,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.foreground,
              ),
            ),
          ),
          ...children,
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _navTile(String title, String subtitle, IconData icon) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 18, color: AppColors.primary),
      ),
      title: Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.foreground)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12, color: AppColors.mutedForeground)),
      trailing: const Icon(Icons.chevron_right, color: AppColors.mutedForeground, size: 20),
      onTap: () {},
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
    );
  }

  Widget _toggleTile(String title, String subtitle, IconData icon, bool value, ValueChanged<bool> onChanged) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 18, color: AppColors.primary),
      ),
      title: Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.foreground)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12, color: AppColors.mutedForeground)),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeTrackColor: AppColors.primary,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
    );
  }
}
