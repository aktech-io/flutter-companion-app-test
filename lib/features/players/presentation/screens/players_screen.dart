import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../../../core/widgets/error_view.dart';
import '../../domain/models/player_models.dart';
import '../providers/players_provider.dart';
import 'player_form_sheet.dart';

class PlayersScreen extends ConsumerWidget {
  const PlayersScreen({super.key});

  static const _navy = Color(0xFF1B3A5C);
  static const _amber = Color(0xFFE8A020);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playersAsync = ref.watch(savedPlayersProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.card,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: _navy),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'My Players',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: _navy,
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: _amber,
        onPressed: () => _showForm(context),
        child: const Icon(Icons.person_add, color: Colors.white),
      ),
      body: playersAsync.when(
        loading: () => const LoadingIndicator(message: 'Loading players...'),
        error: (e, _) => ErrorView(
          message: e.toString(),
          onRetry: () => ref.invalidate(savedPlayersProvider),
        ),
        data: (players) => players.isEmpty
            ? _emptyState()
            : _buildList(context, ref, players),
      ),
    );
  }

  Widget _emptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.people_outline, size: 48, color: _navy.withValues(alpha: 0.3)),
          const SizedBox(height: 12),
          Text(
            'No saved players',
            style: GoogleFonts.inter(fontSize: 16, color: AppColors.mutedForeground),
          ),
          const SizedBox(height: 4),
          Text(
            'Add players you frequently book with',
            style: GoogleFonts.inter(fontSize: 13, color: AppColors.mutedForeground),
          ),
        ],
      ),
    );
  }

  Widget _buildList(BuildContext context, WidgetRef ref, List<SavedPlayer> players) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: players.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final player = players[index];
        return Dismissible(
          key: Key(player.id),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            decoration: BoxDecoration(
              color: AppColors.destructive,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.delete, color: Colors.white),
          ),
          confirmDismiss: (_) => showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text('Delete Player'),
              content: Text('Remove ${player.displayName}?'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  style: TextButton.styleFrom(foregroundColor: AppColors.destructive),
                  child: const Text('Delete'),
                ),
              ],
            ),
          ),
          onDismissed: (_) async {
            await ref.read(playersServiceProvider).deletePlayer(player.id);
            ref.invalidate(savedPlayersProvider);
          },
          child: _playerTile(context, player),
        );
      },
    );
  }

  Widget _playerTile(BuildContext context, SavedPlayer player) {
    final initials = player.displayName
        .split(' ')
        .where((w) => w.isNotEmpty)
        .take(2)
        .map((w) => w[0].toUpperCase())
        .join();

    return GestureDetector(
      onTap: () => _showForm(context, player: player),
      child: Container(
        padding: const EdgeInsets.all(14),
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
        child: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: _navy.withValues(alpha: 0.1),
              child: Text(
                initials,
                style: GoogleFonts.montserrat(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: _navy,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        player.displayName,
                        style: GoogleFonts.dmSans(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: _navy,
                        ),
                      ),
                      if (player.linkedUserId != null) ...[
                        const SizedBox(width: 6),
                        Icon(Icons.link, size: 14, color: AppColors.success),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    [
                      if (player.phone != null) player.phone!,
                      if (player.relationship != null && player.relationship!.isNotEmpty)
                        player.relationship!,
                      '${player.timesPlayed} games',
                    ].join(' \u2022 '),
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: AppColors.mutedForeground,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, size: 16, color: AppColors.mutedForeground),
          ],
        ),
      ),
    );
  }

  void _showForm(BuildContext context, {SavedPlayer? player}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => PlayerFormSheet(player: player),
    );
  }
}
