import 'dart:convert';

/// A single motor-control command for the 4WD differential-drive rover.
///
/// Both [leftSpeed] and [rightSpeed] are integers in **[-255, 255]**.
/// Positive values drive forward; negative values drive in reverse.
class RoverCommand {
  /// Speed of the left motor pair.  Range: −255 … +255.
  final int leftSpeed;

  /// Speed of the right motor pair.  Range: −255 … +255.
  final int rightSpeed;

  const RoverCommand({
    required this.leftSpeed,
    required this.rightSpeed,
  });

  /// Convenience constructor that produces a full-stop command.
  const RoverCommand.stop()
      : leftSpeed = 0,
        rightSpeed = 0;

  // ── Serialisation ────────────────────────────────────────────────────────────

  /// Returns the JSON string that is sent over WebSocket to the ESP32.
  ///
  /// Example output: `{"leftSpeed":255,"rightSpeed":128}`
  String toJson() => jsonEncode({
        'leftSpeed': leftSpeed,
        'rightSpeed': rightSpeed,
      });

  // ── Equality ─────────────────────────────────────────────────────────────────

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RoverCommand &&
          other.leftSpeed == leftSpeed &&
          other.rightSpeed == rightSpeed;

  @override
  int get hashCode => Object.hash(leftSpeed, rightSpeed);

  @override
  String toString() =>
      'RoverCommand(leftSpeed: $leftSpeed, rightSpeed: $rightSpeed)';
}
