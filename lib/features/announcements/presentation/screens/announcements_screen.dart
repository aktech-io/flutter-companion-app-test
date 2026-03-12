import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';


class AnnouncementsScreen extends StatefulWidget {
  const AnnouncementsScreen({super.key});

  @override
  State<AnnouncementsScreen> createState() => _AnnouncementsScreenState();
}

class _AnnouncementsScreenState extends State<AnnouncementsScreen> {
  final List<_MockAnnouncement> _announcements = [
    _MockAnnouncement(
      'Court Maintenance Notice',
      'Court 3 will be closed for resurfacing from March 15-18. All existing bookings for this period have been moved to Courts 1 and 2. Please check your booking confirmations.',
      'Warning',
      'Mar 12, 2026',
      148,
      true,
    ),
    _MockAnnouncement(
      'New Membership Plans Available',
      'We are excited to announce new flexible membership plans starting April 1st. Choose from monthly, quarterly, or annual options with exclusive member benefits.',
      'Info',
      'Mar 10, 2026',
      148,
      true,
    ),
    _MockAnnouncement(
      'Holiday Schedule Update',
      'Please note that the club will operate on reduced hours during the Easter holiday period (April 17-21). Courts will be available from 10:00 AM to 4:00 PM only.',
      'Info',
      'Mar 8, 2026',
      120,
      true,
    ),
    _MockAnnouncement(
      'Payment System Upgrade',
      'Our Telebirr integration has been upgraded for faster transactions. If you experience any issues, please contact the front desk immediately.',
      'Alert',
      'Mar 5, 2026',
      148,
      true,
    ),
    _MockAnnouncement(
      'Junior Tennis Camp Registration',
      'Registration is now open for the March Junior Tennis Camp (ages 8-16). Sessions run March 25-29, 9AM-12PM. Limited spots available.',
      'Info',
      'Mar 3, 2026',
      85,
      false,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Announcements'),
        backgroundColor: AppColors.card,
        foregroundColor: AppColors.foreground,
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showComposeSheet(),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.primaryForeground,
        icon: const Icon(Icons.edit),
        label: const Text('Compose', style: TextStyle(fontWeight: FontWeight.w600)),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _announcements.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) => _buildAnnouncementCard(_announcements[index]),
      ),
    );
  }

  Widget _buildAnnouncementCard(_MockAnnouncement announcement) {
    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 0,
      color: AppColors.card,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _typeColor(announcement.type).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    _typeIcon(announcement.type),
                    size: 18,
                    color: _typeColor(announcement.type),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              announcement.title,
                              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.foreground),
                            ),
                          ),
                          const SizedBox(width: 8),
                          _typeBadge(announcement.type),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        announcement.body,
                        style: const TextStyle(fontSize: 13, color: AppColors.mutedForeground, height: 1.4),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(color: AppColors.border, height: 1),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.calendar_today, size: 12, color: AppColors.mutedForeground),
                    const SizedBox(width: 4),
                    Text(announcement.date, style: const TextStyle(fontSize: 12, color: AppColors.mutedForeground)),
                  ],
                ),
                Row(
                  children: [
                    const Icon(Icons.people, size: 12, color: AppColors.mutedForeground),
                    const SizedBox(width: 4),
                    Text(
                      '${announcement.recipientCount} recipients',
                      style: const TextStyle(fontSize: 12, color: AppColors.mutedForeground),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Icon(
                      announcement.published ? Icons.check_circle : Icons.schedule,
                      size: 12,
                      color: announcement.published ? AppColors.success : AppColors.mutedForeground,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      announcement.published ? 'Published' : 'Scheduled',
                      style: TextStyle(
                        fontSize: 12,
                        color: announcement.published ? AppColors.success : AppColors.mutedForeground,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _typeColor(String type) {
    return switch (type) {
      'Warning' => AppColors.warning,
      'Alert' => AppColors.destructive,
      _ => AppColors.info,
    };
  }

  IconData _typeIcon(String type) {
    return switch (type) {
      'Warning' => Icons.warning_amber_rounded,
      'Alert' => Icons.error_outline,
      _ => Icons.info_outline,
    };
  }

  Widget _typeBadge(String type) {
    final color = _typeColor(type);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        type,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color),
      ),
    );
  }

  void _showComposeSheet() {
    String selectedType = 'Info';
    bool isScheduled = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return DraggableScrollableSheet(
              initialChildSize: 0.9,
              minChildSize: 0.5,
              maxChildSize: 0.95,
              expand: false,
              builder: (context, scrollController) {
                return SingleChildScrollView(
                  controller: scrollController,
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 40, height: 4,
                          decoration: BoxDecoration(color: AppColors.muted, borderRadius: BorderRadius.circular(2)),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('New Announcement', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.foreground)),
                          IconButton(
                            icon: const Icon(Icons.close, color: AppColors.mutedForeground),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      const Text('Title', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.foreground)),
                      const SizedBox(height: 6),
                      TextField(
                        decoration: InputDecoration(
                          hintText: 'Enter announcement title',
                          hintStyle: const TextStyle(color: AppColors.mutedForeground, fontSize: 14),
                          filled: true,
                          fillColor: AppColors.background,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text('Body', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.foreground)),
                      const SizedBox(height: 6),
                      TextField(
                        maxLines: 5,
                        decoration: InputDecoration(
                          hintText: 'Write your announcement...',
                          hintStyle: const TextStyle(color: AppColors.mutedForeground, fontSize: 14),
                          filled: true,
                          fillColor: AppColors.background,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text('Type', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.foreground)),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: selectedType,
                            isExpanded: true,
                            items: ['Info', 'Warning', 'Alert'].map((t) => DropdownMenuItem(
                              value: t,
                              child: Text(t, style: const TextStyle(fontSize: 14)),
                            )).toList(),
                            onChanged: (v) => setSheetState(() => selectedType = v!),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Schedule for later', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.foreground)),
                          Switch(
                            value: isScheduled,
                            onChanged: (v) => setSheetState(() => isScheduled = v),
                            activeTrackColor: AppColors.primary,
                          ),
                        ],
                      ),
                      if (isScheduled) ...[
                        const SizedBox(height: 8),
                        TextField(
                          decoration: InputDecoration(
                            hintText: 'Select date and time',
                            hintStyle: const TextStyle(color: AppColors.mutedForeground, fontSize: 14),
                            prefixIcon: const Icon(Icons.calendar_today, size: 18, color: AppColors.mutedForeground),
                            filled: true,
                            fillColor: AppColors.background,
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                          ),
                          readOnly: true,
                          onTap: () {},
                        ),
                      ],
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () => Navigator.pop(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: AppColors.primaryForeground,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          child: Text(
                            isScheduled ? 'Schedule Announcement' : 'Publish Now',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}

class _MockAnnouncement {
  final String title;
  final String body;
  final String type;
  final String date;
  final int recipientCount;
  final bool published;
  const _MockAnnouncement(this.title, this.body, this.type, this.date, this.recipientCount, this.published);
}
