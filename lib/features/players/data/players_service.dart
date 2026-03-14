import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/dio_client.dart';
import '../domain/models/player_models.dart';

class PlayersService {
  final _client = DioClient.instance;

  Future<List<SavedPlayer>> listPlayers() async {
    return _client.request(
      ApiEndpoints.myPlayers,
      fromJson: (data) => (data as List)
          .map((e) => SavedPlayer.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Future<SavedPlayer> createPlayer({
    required String displayName,
    String? phone,
    String? relationship,
  }) async {
    return _client.request(
      ApiEndpoints.myPlayers,
      method: 'POST',
      data: {
        'display_name': displayName,
        if (phone != null && phone.isNotEmpty) 'phone': phone,
        if (relationship != null && relationship.isNotEmpty)
          'relationship': relationship,
      },
      fromJson: (data) =>
          SavedPlayer.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<SavedPlayer> getPlayer(String id) async {
    return _client.request(
      ApiEndpoints.myPlayer(id),
      fromJson: (data) =>
          SavedPlayer.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<SavedPlayer> updatePlayer(
    String id, {
    String? displayName,
    String? phone,
    String? relationship,
  }) async {
    return _client.request(
      ApiEndpoints.myPlayer(id),
      method: 'PUT',
      data: {
        if (displayName != null) 'display_name': displayName,
        if (phone != null) 'phone': phone,
        if (relationship != null) 'relationship': relationship,
      },
      fromJson: (data) =>
          SavedPlayer.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<void> deletePlayer(String id) async {
    await _client.request(
      ApiEndpoints.myPlayer(id),
      method: 'DELETE',
      fromJson: (_) => null,
    );
  }

  Future<PlayerLookupResult?> lookupByPhone(String phone) async {
    try {
      return await _client.request(
        ApiEndpoints.myPlayersLookup,
        method: 'POST',
        data: {'phone': phone},
        fromJson: (data) =>
            PlayerLookupResult.fromJson(data as Map<String, dynamic>),
      );
    } catch (_) {
      return null;
    }
  }
}
