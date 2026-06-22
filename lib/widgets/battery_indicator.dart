import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/rover_provider.dart';

/// Displays the rover's current battery level.
///
/// Reads battery data from [TelemetryData] inside [RoverProvider].
/// Shows **"N/A"** when the ESP32 has not yet reported a `"battery"` key.
/// Once connected and reporting, shows a percentage and an appropriate icon.
class BatteryIndicator extends StatelessWidget {
  const BatteryIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    // Use select to rebuild only when the battery value actually changes.
    final battery = context.select<RoverProvider, double?>(
      (p) => p.telemetry.batteryPercent,
    );

    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.all(4),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(_icon(battery), color: _color(battery), size: 22),
            const SizedBox(width: 6),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Battery', style: theme.textTheme.labelSmall),
                Text(
                  battery != null
                      ? '${battery.toStringAsFixed(0)}%'
                      : 'N/A',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: _color(battery),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  IconData _icon(double? v) {
    if (v == null) return Icons.battery_unknown;
    if (v > 80) return Icons.battery_full;
    if (v > 60) return Icons.battery_5_bar;
    if (v > 40) return Icons.battery_3_bar;
    if (v > 20) return Icons.battery_2_bar;
    return Icons.battery_alert;
  }

  /// Returns a semantic colour or `null` (uses the default theme colour).
  Color? _color(double? v) {
    if (v == null) return null;
    if (v > 50) return Colors.green;
    if (v > 20) return Colors.orange;
    return Colors.red;
  }
}
