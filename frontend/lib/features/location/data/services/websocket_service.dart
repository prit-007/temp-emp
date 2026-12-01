import 'dart:async';
import 'dart:convert';
import 'package:logger/logger.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:web_socket_channel/status.dart' as status;
import '../models/location_ping.dart';

enum WebSocketState { disconnected, connecting, connected, error }

class WebSocketService {
  final String _url;
  final String _token;
  final Logger _logger = Logger();

  WebSocketChannel? _channel;
  late StreamController<LocationPing> _locationUpdateController;
  late StreamController<WebSocketState> _stateController;
  WebSocketState _state = WebSocketState.disconnected;
  Timer? _reconnectTimer;
  int _reconnectAttempts = 0;
  static const int _maxReconnectAttempts = 5;
  static const Duration _reconnectDelay = Duration(seconds: 2);

  WebSocketService({
    required String url,
    required String token,
  })  : _url = url,
        _token = token {
    _locationUpdateController = StreamController<LocationPing>.broadcast();
    _stateController = StreamController<WebSocketState>.broadcast();
  }

  /// Get the current connection state
  WebSocketState get state => _state;

  /// Stream of location updates from WebSocket
  Stream<LocationPing> get locationUpdates => _locationUpdateController.stream;

  /// Stream of connection state changes
  Stream<WebSocketState> get stateChanges => _stateController.stream;

  /// Connect to WebSocket server
  Future<void> connect() async {
    if (_state == WebSocketState.connecting ||
        _state == WebSocketState.connected) {
      _logger.w('Already connecting or connected');
      return;
    }

    _updateState(WebSocketState.connecting);
    _logger.i('Connecting to WebSocket: $_url');

    try {
      _channel = WebSocketChannel.connect(
        Uri.parse(_url),
      );

      // Listen to incoming messages
      _channel!.stream.listen(
        _handleMessage,
        onError: _handleError,
        onDone: _handleDone,
      );

      // Send initial connection message
      _sendMessage({
        'type': 'connection_init',
        'timestamp': DateTime.now().toIso8601String(),
      });

      _updateState(WebSocketState.connected);
      _reconnectAttempts = 0;
      _logger.i('WebSocket connected successfully');
    } catch (e) {
      _logger.e('Connection failed: $e');
      _updateState(WebSocketState.error);
      _scheduleReconnect();
    }
  }

  /// Handle incoming WebSocket messages
  void _handleMessage(dynamic message) {
    try {
      final data = jsonDecode(message as String) as Map<String, dynamic>;
      final msgType = data['type'] as String?;

      switch (msgType) {
        case 'location_update':
          _handleLocationUpdate(data);
        case 'pong':
          _logger.d('Received pong');
        case 'error':
          _logger.e('Server error: ${data['message']}');
        default:
          _logger.d('Unknown message type: $msgType');
      }
    } catch (e) {
      _logger.e('Error parsing message: $e');
    }
  }

  /// Handle location update messages
  void _handleLocationUpdate(Map<String, dynamic> data) {
    try {
      final ping = LocationPing(
        id: data['id'] as String? ?? '',
        employeeId: data['employee_id'] as String? ?? '',
        employeeName: data['employee_name'] as String? ?? '',
        latitude: (data['latitude'] as num).toDouble(),
        longitude: (data['longitude'] as num).toDouble(),
        accuracy: (data['accuracy'] as num).toDouble(),
        timestamp: DateTime.parse(
            data['timestamp'] as String? ?? DateTime.now().toIso8601String()),
      );

      _locationUpdateController.add(ping);
      _logger.d('Location update received: ${ping.employeeId}');
    } catch (e) {
      _logger.e('Error parsing location update: $e');
    }
  }

  /// Handle WebSocket errors
  void _handleError(error) {
    _logger.e('WebSocket error: $error');
    _updateState(WebSocketState.error);
    _scheduleReconnect();
  }

  /// Handle WebSocket connection closed
  void _handleDone() {
    _logger.i('WebSocket connection closed');
    _updateState(WebSocketState.disconnected);
    _scheduleReconnect();
  }

  /// Schedule reconnection attempt
  void _scheduleReconnect() {
    if (_reconnectAttempts >= _maxReconnectAttempts) {
      _logger.e('Max reconnection attempts reached');
      return;
    }

    _reconnectTimer?.cancel();
    _reconnectAttempts++;
    final delay = _reconnectDelay * _reconnectAttempts;
    _logger.i('Scheduling reconnect attempt $_reconnectAttempts in $delay');

    _reconnectTimer = Timer(delay, () {
      connect();
    });
  }

  /// Send a location ping to the server
  void sendLocationUpdate(LocationPing ping) {
    final message = {
      'type': 'location_update',
      'id': ping.id,
      'employee_id': ping.employeeId,
      'employee_name': ping.employeeName,
      'latitude': ping.latitude,
      'longitude': ping.longitude,
      'accuracy': ping.accuracy,
      'timestamp': ping.timestamp.toIso8601String(),
    };

    _sendMessage(message);
  }

  /// Send a ping message to keep connection alive
  void sendPing() {
    _sendMessage({
      'type': 'ping',
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  /// Send a message to the server
  void _sendMessage(Map<String, dynamic> message) {
    if (_state != WebSocketState.connected) {
      _logger.w('Cannot send message: not connected');
      return;
    }

    try {
      _channel?.sink.add(jsonEncode(message));
      _logger.d('Message sent: ${message['type']}');
    } catch (e) {
      _logger.e('Error sending message: $e');
    }
  }

  /// Update the connection state
  void _updateState(WebSocketState newState) {
    if (_state != newState) {
      _state = newState;
      _stateController.add(newState);
      _logger.i('WebSocket state changed to: $newState');
    }
  }

  /// Disconnect from WebSocket server
  Future<void> disconnect() async {
    _reconnectTimer?.cancel();
    _logger.i('Disconnecting WebSocket');

    try {
      await _channel?.sink.close(status.goingAway);
    } catch (e) {
      _logger.e('Error closing WebSocket: $e');
    }

    _updateState(WebSocketState.disconnected);
  }

  /// Cleanup resources
  Future<void> dispose() async {
    await disconnect();
    await _locationUpdateController.close();
    await _stateController.close();
    _logger.i('WebSocketService disposed');
  }
}
