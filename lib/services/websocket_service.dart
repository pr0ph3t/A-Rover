import 'dart:async';

import 'package:web_socket_channel/web_socket_channel.dart';

import '../models/connection_status.dart';

/// Manages the WebSocket connection to the ESP32 rover.
///
/// Responsibilities
/// ─────────────────
/// • Connect / disconnect on demand.
/// • Automatically reconnect every [_reconnectDelay] when the connection
///   drops unexpectedly.
/// • Expose broadcast streams for [statusStream] and [messageStream] so
///   that the provider layer can react to changes without tight coupling.
/// • Send raw JSON strings to the rover via [sendCommand].
///
/// ESP32 WebSocket endpoint
/// ────────────────────────
/// Default URL: `ws://<ip>:81`
/// The port 81 is the default for the popular *arduinoWebSockets* library.
/// If your firmware uses a different port (e.g. 80 with path `/ws`) update
/// [_wsPort] or the [_buildUri] helper accordingly.
class WebSocketService {
  // ── Configuration ─────────────────────────────────────────────────────────

  /// WebSocket port served by the ESP32.
  static const int _wsPort = 81;

  /// Timeout waiting for the WebSocket handshake to complete.
  static const Duration _connectTimeout = Duration(seconds: 5);

  /// Delay before an automatic reconnection attempt.
  static const Duration _reconnectDelay = Duration(seconds: 3);

  // ── Private state ─────────────────────────────────────────────────────────

  WebSocketChannel? _channel;
  StreamSubscription<dynamic>? _channelSub;
  Timer? _reconnectTimer;

  bool _isConnecting = false;

  /// Set to `true` when the user explicitly calls [disconnect]; prevents
  /// the auto-reconnect logic from kicking in.
  bool _intentionalDisconnect = false;

  String _ipAddress = '192.168.4.1';

  // ── Public streams ────────────────────────────────────────────────────────

  final _statusCtrl = StreamController<ConnectionStatus>.broadcast();
  final _messageCtrl = StreamController<String>.broadcast();

  /// Emits a new [ConnectionStatus] whenever the connection state changes.
  Stream<ConnectionStatus> get statusStream => _statusCtrl.stream;

  /// Emits each raw JSON string received from the rover.
  Stream<String> get messageStream => _messageCtrl.stream;

  // ── Public API ────────────────────────────────────────────────────────────

  /// Connects to the rover at [ipAddress].
  ///
  /// Any existing connection is cleanly closed before opening the new one.
  Future<void> connect(String ipAddress) async {
    _intentionalDisconnect = false;
    _ipAddress = ipAddress.trim();
    _cancelReconnect();
    _closeChannel();
    await _doConnect();
  }

  /// Closes the connection and suppresses future auto-reconnect attempts.
  void disconnect() {
    _intentionalDisconnect = true;
    _isConnecting = false;
    _cancelReconnect();
    _closeChannel();
    _statusCtrl.add(ConnectionStatus.disconnected);
  }

  /// Sends a raw JSON [command] string to the rover.
  ///
  /// Returns `true` on success, `false` if there is no open channel.
  bool sendCommand(String command) {
    if (_channel == null) return false;
    try {
      _channel!.sink.add(command);
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Releases all resources.  Call this when the owning object is disposed.
  void dispose() {
    _intentionalDisconnect = true;
    _cancelReconnect();
    _closeChannel();
    _statusCtrl.close();
    _messageCtrl.close();
  }

  // ── Internal connection logic ─────────────────────────────────────────────

  Future<void> _doConnect() async {
    if (_isConnecting || _intentionalDisconnect) return;
    _isConnecting = true;
    _statusCtrl.add(ConnectionStatus.connecting);

    try {
      final uri = _buildUri(_ipAddress);
      _channel = WebSocketChannel.connect(uri);

      // Wait for the WebSocket handshake.  Throws on timeout or rejection.
      await _channel!.ready.timeout(_connectTimeout);

      _isConnecting = false;
      _statusCtrl.add(ConnectionStatus.connected);

      // Subscribe to incoming frames from the rover.
      _channelSub = _channel!.stream.listen(
        (data) => _messageCtrl.add(data.toString()),
        onError: (_) => _onConnectionLost(),
        onDone: _onConnectionLost,
      );
    } catch (_) {
      // Handshake failed or timed out.
      _isConnecting = false;
      _channel = null;
      _statusCtrl.add(ConnectionStatus.disconnected);
      if (!_intentionalDisconnect) _scheduleReconnect();
    }
  }

  /// Called when the channel closes or errors after a successful connection.
  void _onConnectionLost() {
    _channel = null;
    _channelSub = null;
    if (!_intentionalDisconnect) {
      _statusCtrl.add(ConnectionStatus.disconnected);
      _scheduleReconnect();
    }
  }

  void _scheduleReconnect() {
    if (_intentionalDisconnect) return;
    _cancelReconnect();
    _reconnectTimer = Timer(_reconnectDelay, () {
      if (!_intentionalDisconnect) _doConnect();
    });
  }

  void _cancelReconnect() {
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
  }

  void _closeChannel() {
    _channelSub?.cancel();
    _channelSub = null;
    try {
      _channel?.sink.close();
    } catch (_) {}
    _channel = null;
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  /// Builds the `ws://` URI for the given [ip].
  ///
  /// Change [_wsPort] or this method if your ESP32 firmware exposes a
  /// different port / path (e.g. `ws://$ip:80/ws`).
  Uri _buildUri(String ip) => Uri.parse('ws://$ip:$_wsPort');
}
