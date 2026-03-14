import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/players_service.dart';
import '../../domain/models/player_models.dart';

final playersServiceProvider = Provider((ref) => PlayersService());

final savedPlayersProvider =
    FutureProvider.autoDispose<List<SavedPlayer>>((ref) async {
  final service = ref.read(playersServiceProvider);
  return service.listPlayers();
});
