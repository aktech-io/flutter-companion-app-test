import 'dart:async';
import 'dart:convert';

import 'package:web_socket_channel/web_socket_channel.dart';
import '../constants/api_endpoints.dart';

class WebSocketService {
  WebSocketChannel? _channel;
  StreamController<Map<String, dynamic>>? _controller;
  Timer? _reconnectTimer;
  String? _currentRoom;
  bool _disposed = false;

  Stream<Map<String, dynamic>> connect(String room) {
    _currentRoom = room;
    _disposed = false;
    _controller = StreamController<Map<String, dynamic>>.broadcast();
    _connect(room);
    return _controller!.stream;
  }

  void _connect(String room) {
    if (_disposed) return;

    final uri = Uri.parse(
      '${ApiEndpoints.wsBaseUrl}${ApiEndpoints.wsSlots}?room=$room',
    );

    _channel = WebSocketChannel.connect(uri);

    _channel!.stream.listen(
      (data) {
        if (_disposed) return;
        try {
          final json = jsonDecode(data as String) as Map<String, dynamic>;
          _controller?.add(json);
        } catch (_) {}
      },
      onError: (error) {
        if (!_disposed) _scheduleReconnect();
      },
      onDone: () {
        if (!_disposed) _scheduleReconnect();
      },
    );
  }

  void _scheduleReconnect() {
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(const Duration(seconds: 3), () {
      if (!_disposed && _currentRoom != null) {
        _connect(_currentRoom!);
      }
    });
  }

  void disconnect() {
    _disposed = true;
    _reconnectTimer?.cancel();
    _channel?.sink.close();
    _controller?.close();
    _channel = null;
    _controller = null;
    _currentRoom = null;
  }
}
