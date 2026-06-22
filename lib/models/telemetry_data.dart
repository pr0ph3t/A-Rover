import 'dart:convert';

/// Holds the most-recent telemetry payload received from the ESP32 rover.
///
/// The rover can send any JSON back; this class surfaces battery level if
/// the key `"battery"` (numeric, 0-100) is present.
class TelemetryData {
  /// Raw JSON string exactly as received from the rover.
  final String rawJson;

  /// Battery percentage (0–100), or `null` when not reported.
  final double? batteryPercent;

  const TelemetryData({
    required this.rawJson,
    this.batteryPercent,
  });

  /// Empty / initial state – used before any message has been received.
  const TelemetryData.empty()
      : rawJson = '',
        batteryPercent = null;

  /// Whether at least one message has been received.
  bool get hasData => rawJson.isNotEmpty;

  // ── Factory ──────────────────────────────────────────────────────────────────

  /// Parses a raw JSON [string] received from the rover.
  ///
  /// If parsing fails the raw string is still stored so it can be displayed;
  /// structured fields (e.g. [batteryPercent]) will be `null`.
  factory TelemetryData.fromJsonString(String string) {
    try {
      final map = jsonDecode(string) as Map<String, dynamic>;
      return TelemetryData(
        rawJson: string,
        batteryPercent: (map['battery'] as num?)?.toDouble(),
      );
    } catch (_) {
      return TelemetryData(rawJson: string);
    }
  }
}
