import 'dart:async';

import '../../../core/network/websocket_service.dart';

class SlotWebSocketService {
  final WebSocketService _ws = WebSocketService();

  /// Connect to a room identified by "courtId:date".
  Stream<Map<String, dynamic>> connect({
    required String courtId,
    required String date,
  }) {
    return _ws.connect('$courtId:$date');
  }

  void disconnect() {
    _ws.disconnect();
  }
}
