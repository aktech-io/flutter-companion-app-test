import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/network/api_response.dart';
import '../../domain/models/admin_court_models.dart';
import '../providers/admin_courts_provider.dart';

final _blockedSlotsProvider = FutureProvider.family<
    ApiSuccess<List<BlockedSlotResponse>>, String>((ref, courtId) async {
  final service = ref.read(adminCourtsServiceProvider);
  return service.listBlockedSlots(courtId);
});

class BlockedSlotsScreen extends ConsumerWidget {
  final String courtId;
  final String courtName;

  const BlockedSlotsScreen({
    super.key,
    required this.courtId,
    required this.courtName,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final blockedAsync = ref.watch(_blockedSlotsProvider(courtId));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Blocked Slots - $courtName'),
        backgroundColor: AppColors.card,
        foregroundColor: AppColors.foreground,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: AppColors.primary),
            onPressed: () =>
                _showCreateBlockDialog(context, ref),
          ),
        ],
      ),
      body: blockedAsync.when(
        loading: () =>
            const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(e.toString())),
        data: (result) {
          if (result.data.isEmpty) {
            return const Center(
              child: Text('No blocked slots',
                  style:
                      TextStyle(color: AppColors.mutedForeground)),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: result.data.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final b = result.data[index];
              return Card(
                elevation: 0,
                color: AppColors.card,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
                child: ListTile(
                  leading: const Icon(Icons.block,
                      color: AppColors.destructive),
                  title: Text(
                    '${b.startTime} - ${b.endTime} (${b.blockType})',
                    style: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    b.reason ?? b.date ?? 'Recurring',
                    style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.mutedForeground),
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline,
                        color: AppColors.destructive, size: 20),
                    onPressed: () async {
                      try {
                        await ref
                            .read(adminCourtsServiceProvider)
                            .deleteBlockedSlot(b.id);
                        ref.invalidate(
                            _blockedSlotsProvider(courtId));
                      } on ApiRequestException catch (e) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(e.userMessage)),
                          );
                        }
                      }
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _showCreateBlockDialog(BuildContext context, WidgetRef ref) {
    final startCtrl = TextEditingController(text: '09:00');
    final endCtrl = TextEditingController(text: '10:00');
    final reasonCtrl = TextEditingController();
    final dateCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Block Time Slot'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: dateCtrl,
              decoration: const InputDecoration(
                  labelText: 'Date (YYYY-MM-DD)'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: startCtrl,
              decoration:
                  const InputDecoration(labelText: 'Start Time (HH:MM)'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: endCtrl,
              decoration:
                  const InputDecoration(labelText: 'End Time (HH:MM)'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: reasonCtrl,
              decoration:
                  const InputDecoration(labelText: 'Reason (optional)'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              try {
                await ref
                    .read(adminCourtsServiceProvider)
                    .createBlockedSlot(
                      courtId: courtId,
                      blockType: 'SINGLE',
                      date: dateCtrl.text,
                      startTime: startCtrl.text,
                      endTime: endCtrl.text,
                      reason: reasonCtrl.text.isNotEmpty
                          ? reasonCtrl.text
                          : null,
                    );
                ref.invalidate(_blockedSlotsProvider(courtId));
                if (ctx.mounted) Navigator.pop(ctx);
              } on ApiRequestException catch (e) {
                if (ctx.mounted) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    SnackBar(content: Text(e.userMessage)),
                  );
                }
              }
            },
            child: const Text('Block'),
          ),
        ],
      ),
    );
  }
}
