import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/network/api_response.dart';
import '../../domain/models/admin_court_models.dart';
import '../providers/admin_courts_provider.dart';

final _pricingRulesProvider = FutureProvider.family<
    ApiSuccess<List<PricingHistoryResponse>>, String>((ref, courtId) async {
  final service = ref.read(adminCourtsServiceProvider);
  return service.listPricingHistory(courtId);
});

class PricingRulesScreen extends ConsumerWidget {
  final String courtId;
  final String courtName;

  const PricingRulesScreen({
    super.key,
    required this.courtId,
    required this.courtName,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(_pricingRulesProvider(courtId));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Pricing - $courtName'),
        backgroundColor: AppColors.card,
        foregroundColor: AppColors.foreground,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: AppColors.primary),
            onPressed: () => _showCreatePricingDialog(context, ref),
          ),
        ],
      ),
      body: historyAsync.when(
        loading: () =>
            const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(e.toString())),
        data: (result) {
          if (result.data.isEmpty) {
            return const Center(
              child: Text('No pricing history',
                  style:
                      TextStyle(color: AppColors.mutedForeground)),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: result.data.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final h = result.data[index];
              return Card(
                elevation: 0,
                color: AppColors.card,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
                child: ListTile(
                  title: Text('Changed by ${h.changedByName}',
                      style: const TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w600)),
                  subtitle: Text(h.changedAt,
                      style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.mutedForeground)),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _showCreatePricingDialog(BuildContext context, WidgetRef ref) {
    final nameCtrl = TextEditingController();
    final rateCtrl = TextEditingController();
    bool isPeak = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Add Pricing Rule'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration:
                    const InputDecoration(labelText: 'Rule Name'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: rateCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                    labelText: 'Rate per Hour (ETB)'),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                title: const Text('Peak Rate'),
                value: isPeak,
                onChanged: (v) =>
                    setDialogState(() => isPeak = v),
                contentPadding: EdgeInsets.zero,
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
                      .createPricingRule(
                        courtId,
                        name: nameCtrl.text,
                        ratePerHour: rateCtrl.text,
                        isPeak: isPeak,
                        effectiveFrom: DateTime.now().toIso8601String(),
                      );
                  ref.invalidate(_pricingRulesProvider(courtId));
                  if (ctx.mounted) Navigator.pop(ctx);
                } on ApiRequestException catch (e) {
                  if (ctx.mounted) {
                    ScaffoldMessenger.of(ctx).showSnackBar(
                      SnackBar(content: Text(e.userMessage)),
                    );
                  }
                }
              },
              child: const Text('Create'),
            ),
          ],
        ),
      ),
    );
  }
}
