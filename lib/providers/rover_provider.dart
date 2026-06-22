import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/connection_status.dart';
import '../models/rover_command.dart';
import '../models/telemetry_data.dart';
import '../services/websocket_service.dart';

/// Central state manager for the A Rover Controller.
///
/// Responsibilities
/// ─────────────────
/// • Expose connection status, last telemetry, current motor command and
///   the speed-multiplier slider value to the UI via [ChangeNotifier].
/// • Bridge joystick input (normalised x/y) to differential-drive motor
///   speeds using the standard tank-drive mixing algorithm.
/// • Drive a 20 Hz periodic timer that continuously pushes the current
///   command over WebSocket so the rover always has fresh data.
/// • Delegate all transport details to [WebSocketService].
class RoverProvider extends ChangeNotifier {
  // ── Dependencies ──────────────────────────────────────────────────────────

  final WebSocketService _ws = WebSocketService();

  StreamSubscription<ConnectionStatus>? _statusSub;
  StreamSubscription<String>? _messageSub;

  /// Fires every 50 ms → 20 Hz command rate.
  Timer? _sendTimer;

  // ── State ─────────────────────────────────────────────────────────────────

  ConnectionStatus _status = ConnectionStatus.disconnected;
  String _ipAddress = '192.168.4.1';

  /// Speed multiplier applied to joystick output.  Range: 0.0 – 1.0.
  double _speedPercent = 0.70; // 70 % default

  /// The most-recently calculated motor command.
  RoverCommand _cmd = const RoverCommand.stop();

  /// Most-recent telemetry frame received from the rover.
  TelemetryData _telemetry = const TelemetryData.empty();

  // ── Getters ───────────────────────────────────────────────────────────────

  ConnectionStatus get connectionStatus => _status;
  String get ipAddress => _ipAddress;
  double get speedPercent => _speedPercent;
  RoverCommand get currentCommand => _cmd;
  TelemetryData get telemetry => _telemetry;

  // ── Lifecycle ─────────────────────────────────────────────────────────────

  RoverProvider() {
    _subscribeToService();
    _startSendTimer();
  }

  @override
  void dispose() {
    _sendTimer?.cancel();
    _statusSub?.cancel();
    _messageSub?.cancel();
    _ws.dispose();
    super.dispose();
  }

  // ── Connection control ────────────────────────────────────────────────────

  /// Opens a WebSocket connection to the rover at the current [ipAddress].
  void connect() => _ws.connect(_ipAddress);

  /// Closes the connection and immediately stops the motors.
  void disconnect() {
    _cmd = const RoverCommand.stop();
    _ws.disconnect();
    notifyListeners();
  }

  /// Updates the target IP address (called by the text-field's onChanged).
  void setIpAddress(String ip) => _ipAddress = ip.trim();

  // ── Joystick input ────────────────────────────────────────────────────────

  /// Called continuously while the joystick is being dragged.
  ///
  /// [x] horizontal axis: −1 (full left) … +1 (full right)
  /// [y] vertical  axis : −1 (full back) … +1 (full forward)
  void updateJoystick(double x, double y) => _calculateMotorSpeeds(x, y);

  /// Called when the user lifts their finger from the joystick.
  ///
  /// Sends a stop command immediately (does not wait for the next timer tick).
  void releaseJoystick() {
    _cmd = const RoverCommand.stop();
    _sendNow();
    notifyListeners();
  }

  // ── Speed control ─────────────────────────────────────────────────────────

  /// Updates the global speed multiplier.  [value] must be in [0.0, 1.0].
  void setSpeedPercent(double value) {
    _speedPercent = value.clamp(0.0, 1.0);
    notifyListeners();
  }

  // ── Emergency stop ────────────────────────────────────────────────────────

  /// Immediately zeroes both motors and pushes the stop command.
  void emergencyStop() {
    _cmd = const RoverCommand.stop();
    _sendNow();
    notifyListeners();
  }

  // ── Private helpers ───────────────────────────────────────────────────────

  /// Subscribes to the WebSocket service streams.
  void _subscribeToService() {
    _statusSub = _ws.statusStream.listen((s) {
      _status = s;
      // Reset command on disconnect so stale speeds are never replayed.
      if (s != ConnectionStatus.connected) {
        _cmd = const RoverCommand.stop();
      }
      notifyListeners();
    });

    _messageSub = _ws.messageStream.listen((json) {
      _telemetry = TelemetryData.fromJsonString(json);
      notifyListeners();
    });
  }

  /// Starts the 20 Hz send loop.
  ///
  /// Sends the current command every 50 ms when connected.  This acts as
  /// both a continuous control signal and a keep-alive heartbeat so the
  /// ESP32 can detect a lost controller.
  void _startSendTimer() {
    _sendTimer = Timer.periodic(const Duration(milliseconds: 50), (_) {
      if (_status == ConnectionStatus.connected) {
        _ws.sendCommand(_cmd.toJson());
      }
    });
  }

  /// Sends [_cmd] right now, bypassing the 50 ms timer interval.
  void _sendNow() {
    if (_status == ConnectionStatus.connected) {
      _ws.sendCommand(_cmd.toJson());
    }
  }

  /// Converts normalised joystick axes to differential-drive motor speeds.
  ///
  /// Algorithm (tank-drive / skid-steer mixing):
  /// ```
  /// leftRaw  = y + x
  /// rightRaw = y − x
  /// ```
  /// If either raw value would exceed ±1 both are scaled down proportionally
  /// so the speed *ratio* (i.e. the turn radius) is preserved.
  void _calculateMotorSpeeds(double x, double y) {
    double left = y + x;
    double right = y - x;

    // Normalise to keep both values within [−1, 1].
    final maxVal = max(left.abs(), right.abs());
    if (maxVal > 1.0) {
      left /= maxVal;
      right /= maxVal;
    }

    final maxSpeed = (_speedPercent * 255).round();

    _cmd = RoverCommand(
      leftSpeed: (left * maxSpeed).round().clamp(-255, 255),
      rightSpeed: (right * maxSpeed).round().clamp(-255, 255),
    );
    notifyListeners();
  }
}
