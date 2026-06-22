import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/rover_command.dart';
import '../providers/rover_provider.dart';
import '../widgets/battery_indicator.dart';
import '../widgets/connection_panel.dart';
import '../widgets/emergency_stop_button.dart';
import '../widgets/joystick_widget.dart';
import '../widgets/speed_control_panel.dart';
import '../widgets/telemetry_panel.dart';

/// Main (and only) screen of the A Rover Controller.
///
/// Layout (top → bottom)
/// ──────────────────────
/// 1. [ConnectionPanel]     – IP field, connect/disconnect, status badge
/// 2. Joystick area         – [JoystickWidget] + live L/R speed chips
/// 3. Info row              – [BatteryIndicator] | [TelemetryPanel]
/// 4. [SpeedControlPanel]   – speed multiplier slider
/// 5. [EmergencyStopButton] – large red STOP button
///
/// Responsive sizing: joystick grows on tablets (shortest side ≥ 600 dp).
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final shortestSide = MediaQuery.of(context).size.shortestSide;
    final isTablet = shortestSide >= 600;
    final joystickSize = isTablet ? 320.0 : 230.0;

    // Use context.read so this widget never rebuilds due to provider changes;
    // child widgets subscribe to only the slices of state they care about.
    final provider = context.read<RoverProvider>();

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // ── 1. Connection panel ────────────────────────────────────────
            const ConnectionPanel(),

            // ── 2. Joystick + live speed readout ──────────────────────────
            Expanded(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    JoystickWidget(
                      size: joystickSize,
                      onChanged: provider.updateJoystick,
                      onReleased: provider.releaseJoystick,
                    ),
                    const SizedBox(height: 14),
                    const _MotorReadout(),
                  ],
                ),
              ),
            ),

            // ── 3. Battery + telemetry row ─────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  // Battery card keeps its intrinsic width.
                  BatteryIndicator(),
                  // Telemetry card fills the remaining horizontal space.
                  Expanded(child: TelemetryPanel()),
                ],
              ),
            ),

            // ── 4. Speed slider ────────────────────────────────────────────
            const SpeedControlPanel(),

            // ── 5. Emergency stop ──────────────────────────────────────────
            const EmergencyStopButton(),
          ],
        ),
      ),
    );
  }
}

// ── Live motor speed readout ───────────────────────────────────────────────

/// Two pill-shaped chips showing the current left and right motor speeds.
///
/// Updates at the same frequency as the provider (driven by joystick drags
/// and the 20 Hz send timer) so the user can see exactly what the rover
/// is receiving.
class _MotorReadout extends StatelessWidget {
  const _MotorReadout();

  @override
  Widget build(BuildContext context) {
    // select rebuilds only when the command changes, not on every notification.
    final cmd = context.select<RoverProvider, RoverCommand>(
      (p) => p.currentCommand,
    );

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _SpeedChip(label: 'L: ${cmd.leftSpeed}'),
        const SizedBox(width: 12),
        _SpeedChip(label: 'R: ${cmd.rightSpeed}'),
      ],
    );
  }
}

class _SpeedChip extends StatelessWidget {
  final String label;
  const _SpeedChip({required this.label});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: 'monospace',
          fontWeight: FontWeight.bold,
          fontSize: 13,
          color: cs.onSurface,
        ),
      ),
    );
  }
}
