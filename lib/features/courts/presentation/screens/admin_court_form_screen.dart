import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/network/api_response.dart';
import '../../domain/models/court_models.dart';
import '../providers/admin_courts_provider.dart';
import '../providers/courts_provider.dart';

class AdminCourtFormScreen extends ConsumerStatefulWidget {
  final CourtResponse? court; // null = create, non-null = edit

  const AdminCourtFormScreen({super.key, this.court});

  @override
  ConsumerState<AdminCourtFormScreen> createState() =>
      _AdminCourtFormScreenState();
}

class _AdminCourtFormScreenState
    extends ConsumerState<AdminCourtFormScreen> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _displayNameCtrl;
  late final TextEditingController _descriptionCtrl;
  String _status = 'ACTIVE';
  bool _isLoading = false;

  bool get _isEditing => widget.court != null;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.court?.name ?? '');
    _displayNameCtrl =
        TextEditingController(text: widget.court?.displayName ?? '');
    _descriptionCtrl =
        TextEditingController(text: widget.court?.description ?? '');
    if (widget.court != null) {
      _status = courtStatusToString(widget.court!.status);
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _displayNameCtrl.dispose();
    _descriptionCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _isLoading = true);
    try {
      final service = ref.read(adminCourtsServiceProvider);
      if (_isEditing) {
        await service.updateCourt(
          widget.court!.id,
          displayName: _displayNameCtrl.text,
          description: _descriptionCtrl.text,
          status: _status,
        );
      } else {
        await service.createCourt(
          name: _nameCtrl.text,
          displayName: _displayNameCtrl.text,
          description: _descriptionCtrl.text,
          operatingHours: {
            'monday': {'start': '06:00', 'end': '22:00'},
            'tuesday': {'start': '06:00', 'end': '22:00'},
            'wednesday': {'start': '06:00', 'end': '22:00'},
            'thursday': {'start': '06:00', 'end': '22:00'},
            'friday': {'start': '06:00', 'end': '22:00'},
            'saturday': {'start': '08:00', 'end': '20:00'},
            'sunday': {'start': '08:00', 'end': '20:00'},
          },
        );
      }
      ref.invalidate(courtsProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content:
                Text('Court ${_isEditing ? "updated" : "created"} successfully'),
            backgroundColor: AppColors.success,
          ),
        );
        context.go('/courts');
      }
    } on ApiRequestException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.userMessage)),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    }
    if (mounted) setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Court' : 'Create Court'),
        backgroundColor: AppColors.card,
        foregroundColor: AppColors.foreground,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (!_isEditing) ...[
            TextField(
              controller: _nameCtrl,
              decoration: InputDecoration(
                labelText: 'Name (slug)',
                hintText: 'court_a',
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
            ),
            const SizedBox(height: 12),
          ],
          TextField(
            controller: _displayNameCtrl,
            decoration: InputDecoration(
              labelText: 'Display Name',
              hintText: 'Court A - Main',
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _descriptionCtrl,
            maxLines: 3,
            decoration: InputDecoration(
              labelText: 'Description',
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
          ),
          if (_isEditing) ...[
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _status,
              items: const [
                DropdownMenuItem(value: 'ACTIVE', child: Text('Active')),
                DropdownMenuItem(
                    value: 'INACTIVE', child: Text('Inactive')),
                DropdownMenuItem(
                    value: 'MAINTENANCE', child: Text('Maintenance')),
              ],
              onChanged: (v) => setState(() => _status = v!),
              decoration: InputDecoration(
                labelText: 'Status',
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ],
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _save,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.primaryForeground,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              child: _isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : Text(_isEditing ? 'Save Changes' : 'Create Court'),
            ),
          ),
        ],
      ),
    );
  }
}
