import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/tier_badge.dart';
import '../../../auth/domain/models/auth_models.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../players/domain/models/player_models.dart';
import '../../../players/presentation/providers/players_provider.dart';

class SelectedPlayer {
  final String? savedPlayerId;
  final String displayName;
  final MemberTier? memberTier;

  const SelectedPlayer({
    this.savedPlayerId,
    required this.displayName,
    this.memberTier,
  });

  Map<String, dynamic> toJson() => {
        if (savedPlayerId != null) 'saved_player_id': savedPlayerId,
        'display_name': displayName,
        if (memberTier != null) 'member_tier': memberTierToString(memberTier!),
      };
}

class PlayerSelector extends ConsumerStatefulWidget {
  final ValueChanged<List<SelectedPlayer>> onChanged;
  final List<SelectedPlayer> initialPlayers;

  const PlayerSelector({
    super.key,
    required this.onChanged,
    this.initialPlayers = const [],
  });

  @override
  ConsumerState<PlayerSelector> createState() => _PlayerSelectorState();
}

class _PlayerSelectorState extends ConsumerState<PlayerSelector> {
  static const _navy = Color(0xFF1B3A5C);
  static const _amber = Color(0xFFE8A020);
  static const _maxPlayers = 4;

  late List<SelectedPlayer> _players;

  @override
  void initState() {
    super.initState();
    _players = List.from(widget.initialPlayers);
    if (_players.isEmpty) {
      // Auto-add current user
      WidgetsBinding.instance.addPostFrameCallback((_) => _addSelf());
    }
  }

  void _addSelf() {
    final user = ref.read(authProvider).user;
    if (user == null) return;
    final self = SelectedPlayer(
      displayName: user.fullName,
      memberTier: user.memberTier,
    );
    setState(() => _players = [self]);
    widget.onChanged(_players);
  }

  void _addFromSaved(SavedPlayer saved) {
    if (_players.length >= _maxPlayers) return;
    final player = SelectedPlayer(
      savedPlayerId: saved.id,
      displayName: saved.displayName,
    );
    setState(() => _players = [..._players, player]);
    widget.onChanged(_players);
    Navigator.pop(context);
  }

  void _addGuest(String name) {
    if (_players.length >= _maxPlayers || name.trim().isEmpty) return;
    final player = SelectedPlayer(
      displayName: name.trim(),
      memberTier: MemberTier.walkingCustomer,
    );
    setState(() => _players = [..._players, player]);
    widget.onChanged(_players);
  }

  void _removePlayer(int index) {
    if (index == 0) return; // Can't remove self
    setState(() {
      _players = List.from(_players)..removeAt(index);
    });
    widget.onChanged(_players);
  }

  void _showAddSheet() {
    final savedAsync = ref.read(savedPlayersProvider);
    final guestCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 24, right: 24, top: 24,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Add Player',
              style: GoogleFonts.montserrat(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: _navy,
              ),
            ),
            const SizedBox(height: 16),
            // From saved players
            savedAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(8),
                child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
              ),
              error: (_, __) => const SizedBox.shrink(),
              data: (players) {
                final available = players.where((p) =>
                    !_players.any((sp) => sp.savedPlayerId == p.id)).toList();
                if (available.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.only(bottom: 8),
                    child: Text('No saved players available',
                        style: TextStyle(color: AppColors.mutedForeground, fontSize: 13)),
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Saved Players',
                        style: TextStyle(fontSize: 12, color: AppColors.mutedForeground)),
                    const SizedBox(height: 8),
                    ...available.take(5).map((p) => ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            radius: 18,
                            backgroundColor: _navy.withValues(alpha: 0.1),
                            child: Text(
                              p.displayName.isNotEmpty ? p.displayName[0].toUpperCase() : '?',
                              style: TextStyle(color: _navy, fontWeight: FontWeight.w600),
                            ),
                          ),
                          title: Text(p.displayName, style: const TextStyle(fontSize: 14)),
                          subtitle: p.phone != null
                              ? Text(p.phone!, style: const TextStyle(fontSize: 12))
                              : null,
                          trailing: const Icon(Icons.add_circle_outline, color: _navy, size: 20),
                          onTap: () => _addFromSaved(p),
                        )),
                    const Divider(),
                  ],
                );
              },
            ),
            // Add guest manually
            const SizedBox(height: 8),
            const Text('Or add a guest',
                style: TextStyle(fontSize: 12, color: AppColors.mutedForeground)),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: guestCtrl,
                    decoration: const InputDecoration(
                      hintText: 'Guest name',
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () {
                    _addGuest(guestCtrl.text);
                    if (guestCtrl.text.trim().isNotEmpty) {
                      Navigator.pop(ctx);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _navy,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Add'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.people, size: 18, color: _navy),
              const SizedBox(width: 8),
              Text(
                "Who's Playing?",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: _navy,
                ),
              ),
              const Spacer(),
              Text(
                '${_players.length}/$_maxPlayers',
                style: const TextStyle(fontSize: 12, color: AppColors.mutedForeground),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ..._players.asMap().entries.map((entry) {
            final i = entry.key;
            final p = entry.value;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: _navy.withValues(alpha: 0.1),
                    child: Text(
                      p.displayName.isNotEmpty ? p.displayName[0].toUpperCase() : '?',
                      style: TextStyle(
                        color: _navy,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              p.displayName,
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                            ),
                            if (i == 0) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                                decoration: BoxDecoration(
                                  color: _amber.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Text(
                                  'You',
                                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: _amber),
                                ),
                              ),
                            ],
                          ],
                        ),
                        if (p.memberTier != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: TierBadge(tier: p.memberTier!, fontSize: 10),
                          ),
                      ],
                    ),
                  ),
                  if (i > 0)
                    GestureDetector(
                      onTap: () => _removePlayer(i),
                      child: const Icon(Icons.close, size: 16, color: AppColors.mutedForeground),
                    ),
                ],
              ),
            );
          }),
          if (_players.length < _maxPlayers)
            GestureDetector(
              onTap: _showAddSheet,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add_circle_outline, size: 18, color: _navy.withValues(alpha: 0.6)),
                    const SizedBox(width: 6),
                    Text(
                      'Add Player',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: _navy.withValues(alpha: 0.6),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
