import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/rover_provider.dart';

/// Shows the most-recent raw JSON string received from the ESP32.
///
/// While no data has arrived, displays a muted **"No data received"** prompt.
/// Once the rover starts sending frames (battery status, sensor readings, etc.)
/// the raw JSON is displayed verbatim so developers can verify the payload.
class TelemetryPanel extends StatelessWidget {
  const TelemetryPanel({super.key});

  @override
  Widget build(BuildContext context) {
    // Rebuild only when the raw JSON string changes.
    final raw = context.select<RoverProvider, String>(
      (p) => p.telemetry.rawJson,
    );
    final hasData = raw.isNotEmpty;
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.all(4),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Header ───────────────────────────────────────────────────
            Row(
              children: [
                const Icon(Icons.sensors, size: 14),
                const SizedBox(width: 4),
                Text('Telemetry', style: theme.textTheme.labelSmall),
              ],
            ),
            const SizedBox(height: 4),
            // ── Payload ───────────────────────────────────────────────────
            Text(
              hasData ? raw : 'No data received',
              style: theme.textTheme.bodySmall?.copyWith(
                fontFamily: 'monospace',
                color: hasData
                    ? theme.colorScheme.onSurface
                    : theme.colorScheme.onSurface.withValues(alpha: 0.45),
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
