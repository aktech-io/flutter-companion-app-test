import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class AuditLogsScreen extends StatefulWidget {
  const AuditLogsScreen({super.key});

  @override
  State<AuditLogsScreen> createState() => _AuditLogsScreenState();
}

class _AuditLogsScreenState extends State<AuditLogsScreen> {
  String _searchQuery = '';

  final List<_MockAuditLog> _logs = [
    _MockAuditLog(
      'user.login',
      'Tigist Wolde',
      'Admin login from 196.189.xx.xx',
      'Mar 12, 2026 09:15 AM',
      Icons.login,
      AppColors.info,
      '{\n  "ip": "196.189.45.12",\n  "device": "Chrome / macOS",\n  "session_id": "sess_8f2a..."\n}',
    ),
    _MockAuditLog(
      'booking.create',
      'Abebe Kebede',
      'Created booking BK-4521 for Court 1',
      'Mar 12, 2026 09:22 AM',
      Icons.add_circle_outline,
      AppColors.success,
      '{\n  "booking_id": "BK-4521",\n  "court": "Court 1",\n  "time": "10:00 - 11:00",\n  "date": "2026-03-13",\n  "amount": "ETB 200"\n}',
    ),
    _MockAuditLog(
      'court.update',
      'Tigist Wolde',
      'Updated pricing for Court 3 (peak hours)',
      'Mar 12, 2026 10:05 AM',
      Icons.edit,
      AppColors.warning,
      '{\n  "court": "Court 3",\n  "field": "peak_price",\n  "old_value": "ETB 250",\n  "new_value": "ETB 300"\n}',
    ),
    _MockAuditLog(
      'member.update',
      'Tigist Wolde',
      'Suspended member Henok Girma',
      'Mar 11, 2026 03:30 PM',
      Icons.person_off,
      AppColors.destructive,
      '{\n  "member": "Henok Girma",\n  "field": "status",\n  "old_value": "ACTIVE",\n  "new_value": "SUSPENDED",\n  "reason": "Repeated no-shows"\n}',
    ),
    _MockAuditLog(
      'booking.cancel',
      'Henok Girma',
      'Cancelled booking BK-4498',
      'Mar 11, 2026 02:15 PM',
      Icons.cancel,
      AppColors.destructive,
      '{\n  "booking_id": "BK-4498",\n  "court": "Court 3",\n  "refund_amount": "ETB 300",\n  "refund_method": "Telebirr"\n}',
    ),
    _MockAuditLog(
      'payment.received',
      'System',
      'Payment received for BK-4515 via Telebirr',
      'Mar 11, 2026 11:45 AM',
      Icons.payments,
      AppColors.success,
      '{\n  "booking_id": "BK-4515",\n  "amount": "ETB 200",\n  "method": "Telebirr",\n  "tx_ref": "TB-20260311-7829"\n}',
    ),
    _MockAuditLog(
      'announcement.create',
      'Tigist Wolde',
      'Published announcement: Court Maintenance Notice',
      'Mar 11, 2026 10:00 AM',
      Icons.campaign,
      AppColors.info,
      '{\n  "title": "Court Maintenance Notice",\n  "type": "Warning",\n  "recipients": 148,\n  "channels": ["push", "email"]\n}',
    ),
    _MockAuditLog(
      'settings.update',
      'Tigist Wolde',
      'Updated cancellation policy to 24 hours',
      'Mar 10, 2026 04:20 PM',
      Icons.settings,
      AppColors.mutedForeground,
      '{\n  "setting": "cancellation_policy_hours",\n  "old_value": 12,\n  "new_value": 24\n}',
    ),
  ];

  List<_MockAuditLog> get _filteredLogs {
    if (_searchQuery.isEmpty) return _logs;
    return _logs.where((l) =>
        l.action.toLowerCase().contains(_searchQuery.toLowerCase()) ||
        l.actor.toLowerCase().contains(_searchQuery.toLowerCase()) ||
        l.description.toLowerCase().contains(_searchQuery.toLowerCase())).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredLogs;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Audit Logs'),
        backgroundColor: AppColors.card,
        foregroundColor: AppColors.foreground,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.download, color: AppColors.mutedForeground),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: AppColors.card,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    onChanged: (v) => setState(() => _searchQuery = v),
                    decoration: InputDecoration(
                      hintText: 'Search logs...',
                      hintStyle: const TextStyle(color: AppColors.mutedForeground, fontSize: 14),
                      prefixIcon: const Icon(Icons.search, color: AppColors.mutedForeground, size: 20),
                      filled: true,
                      fillColor: AppColors.background,
                      contentPadding: const EdgeInsets.symmetric(vertical: 10),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.date_range, color: AppColors.mutedForeground, size: 20),
                    onPressed: () {},
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                '${filtered.length} log entries',
                style: const TextStyle(fontSize: 12, color: AppColors.mutedForeground, fontWeight: FontWeight.w500),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: filtered.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) => _buildLogTile(filtered[index]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogTile(_MockAuditLog log) {
    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 0,
      color: AppColors.card,
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: log.iconColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(log.icon, size: 18, color: log.iconColor),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.muted,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                log.action,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'monospace',
                  color: AppColors.mutedForeground,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                log.actor,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.foreground),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              log.description,
              style: const TextStyle(fontSize: 12, color: AppColors.cardForeground),
            ),
            const SizedBox(height: 4),
            Text(
              log.timestamp,
              style: const TextStyle(fontSize: 11, color: AppColors.mutedForeground),
            ),
          ],
        ),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Divider(color: AppColors.border),
          const SizedBox(height: 8),
          const Text(
            'Details',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.foreground),
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border, width: 0.5),
            ),
            child: Text(
              log.details,
              style: const TextStyle(
                fontSize: 12,
                fontFamily: 'monospace',
                color: AppColors.cardForeground,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MockAuditLog {
  final String action;
  final String actor;
  final String description;
  final String timestamp;
  final IconData icon;
  final Color iconColor;
  final String details;
  const _MockAuditLog(this.action, this.actor, this.description, this.timestamp, this.icon, this.iconColor, this.details);
}
