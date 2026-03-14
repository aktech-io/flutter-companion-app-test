import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/tier_badge.dart';
import '../../domain/models/player_models.dart';
import '../providers/players_provider.dart';

class PlayerFormSheet extends ConsumerStatefulWidget {
  final SavedPlayer? player;

  const PlayerFormSheet({super.key, this.player});

  @override
  ConsumerState<PlayerFormSheet> createState() => _PlayerFormSheetState();
}

class _PlayerFormSheetState extends ConsumerState<PlayerFormSheet> {
  static const _navy = Color(0xFF1B3A5C);

  late final TextEditingController _nameCtrl;
  late final TextEditingController _phoneCtrl;
  String _relationship = '';
  bool _saving = false;
  bool _lookingUp = false;
  PlayerLookupResult? _lookupResult;

  final _relationships = ['', 'Family', 'Friend', 'Colleague', 'Other'];

  bool get _isEdit => widget.player != null;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.player?.displayName ?? '');
    _phoneCtrl = TextEditingController(text: widget.player?.phone ?? '');
    _relationship = widget.player?.relationship ?? '';
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _lookupPhone() async {
    final phone = _phoneCtrl.text.trim();
    if (phone.isEmpty) return;
    setState(() => _lookingUp = true);
    final result = await ref.read(playersServiceProvider).lookupByPhone(phone);
    if (mounted) {
      setState(() {
        _lookingUp = false;
        _lookupResult = result;
        if (result != null && _nameCtrl.text.isEmpty) {
          _nameCtrl.text = result.fullName;
        }
      });
    }
  }

  Future<void> _save() async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) return;
    setState(() => _saving = true);
    try {
      final service = ref.read(playersServiceProvider);
      if (_isEdit) {
        await service.updatePlayer(
          widget.player!.id,
          displayName: name,
          phone: _phoneCtrl.text.trim(),
          relationship: _relationship,
        );
      } else {
        await service.createPlayer(
          displayName: name,
          phone: _phoneCtrl.text.trim(),
          relationship: _relationship,
        );
      }
      ref.invalidate(savedPlayersProvider);
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed: $e'), backgroundColor: AppColors.destructive),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _isEdit ? 'Edit Player' : 'Add Player',
            style: GoogleFonts.montserrat(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: _navy,
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _nameCtrl,
            decoration: const InputDecoration(labelText: 'Display Name'),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'Phone'),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                height: 48,
                child: ElevatedButton(
                  onPressed: _lookingUp ? null : _lookupPhone,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _navy,
                    foregroundColor: Colors.white,
                  ),
                  child: _lookingUp
                      ? const SizedBox(
                          width: 16, height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Text('Lookup'),
                ),
              ),
            ],
          ),
          if (_lookupResult != null) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.check_circle, size: 16, color: AppColors.success),
                  const SizedBox(width: 8),
                  Text(
                    _lookupResult!.fullName,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(width: 8),
                  if (_lookupResult!.memberTier != null)
                    TierBadge(tier: _lookupResult!.memberTier!, fontSize: 10),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: _relationship,
            decoration: const InputDecoration(labelText: 'Relationship'),
            items: _relationships
                .map((r) => DropdownMenuItem(
                      value: r,
                      child: Text(r.isEmpty ? 'None' : r),
                    ))
                .toList(),
            onChanged: (v) => setState(() => _relationship = v ?? ''),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(
                      width: 20, height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : Text(_isEdit ? 'Update' : 'Add Player'),
            ),
          ),
        ],
      ),
    );
  }
}
