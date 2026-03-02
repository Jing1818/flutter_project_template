import 'dart:async';
import 'dart:convert';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:web_socket_channel/status.dart' as status;
import 'package:shared/utils/logger.dart';

class ApiSocketService {
  static const String TAG = 'ApiSocketService';
  WebSocketChannel? _channel;
  final StreamController<Map<String, dynamic>> _messageController =
      StreamController<Map<String, dynamic>>.broadcast();
  Timer? _heartbeatTimer;
  bool _isConnected = false;

  // Singleton instance
  static final ApiSocketService _instance = ApiSocketService._internal();
  static ApiSocketService get instance => _instance;
  ApiSocketService._internal();

  Stream<Map<String, dynamic>> get messageStream => _messageController.stream;
  bool get isConnected => _isConnected;

  Future<void> connect(String url, {String? token}) async {
    if (_isConnected) return;

    try {
      final uri = Uri.parse(url);
      Logger.instance.log(TAG, 'Connecting to WebSocket: $url');
      _channel = WebSocketChannel.connect(uri);
      _isConnected = true;

      _channel!.stream.listen(
        (message) {
          _handleMessage(message);
        },
        onDone: () {
          Logger.instance.log(TAG, 'WebSocket Closed');
          _cleanup();
        },
        onError: (error) {
          Logger.instance.log(TAG, 'WebSocket Error: $error');
          _cleanup();
        },
      );

      _startHeartbeat();
    } catch (e) {
      Logger.instance.log(TAG, 'WebSocket Connection Failed: $e');
      _cleanup();
    }
  }

  void _handleMessage(dynamic message) {
    try {
      final decoded = jsonDecode(message);
      if (decoded is Map<String, dynamic>) {
        _messageController.add(decoded);
      }
    } catch (e) {
      Logger.instance.log(TAG, 'Error parsing WebSocket message: $e');
    }
  }

  void sendMessage(Map<String, dynamic> data) {
    if (_channel != null && _isConnected) {
      _channel!.sink.add(jsonEncode(data));
    } else {
      Logger.instance.log(TAG, 'Cannot send message: WebSocket not connected');
    }
  }

  void _startHeartbeat() {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      sendMessage({'event': 'ping'});
    });
  }

  void disconnect() {
    if (_channel != null) {
      _channel!.sink.close(status.normalClosure);
      _cleanup();
    }
  }

  void _cleanup() {
    _isConnected = false;
    _heartbeatTimer?.cancel();
    _channel = null;
    // Don't close _messageController as we might reconnect
  }
}
