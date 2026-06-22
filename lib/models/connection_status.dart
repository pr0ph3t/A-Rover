import 'package:flutter/material.dart';

/// Represents the current WebSocket connection state to the ESP32 rover.
enum ConnectionStatus {
  /// No active connection.
  disconnected,

  /// Attempting to establish a WebSocket handshake.
  connecting,

  /// Fully connected and ready to send/receive.
  connected,
}

/// UI-related helpers for [ConnectionStatus].
///
/// Kept in this file for locality; all callers are Flutter widgets anyway.
extension ConnectionStatusUI on ConnectionStatus {
  /// Human-readable label shown in the connection panel.
  String get label => switch (this) {
        ConnectionStatus.disconnected => 'Disconnected',
        ConnectionStatus.connecting => 'Connecting…',
        ConnectionStatus.connected => 'Connected',
      };

  /// Semantic colour for the status indicator dot and text.
  Color get color => switch (this) {
        ConnectionStatus.disconnected => Colors.red,
        ConnectionStatus.connecting => Colors.orange,
        ConnectionStatus.connected => Colors.green,
      };
}
