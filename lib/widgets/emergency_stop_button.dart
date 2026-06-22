import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../providers/rover_provider.dart';

/// Large, prominent emergency-stop button.
///
/// Immediately sends `{"leftSpeed":0,"rightSpeed":0}` to the rover and
/// resets the internal command state.  Uses [HapticFeedback.heavyImpact]
/// for strong tactile confirmation that the stop was registered.
class EmergencyStopButton extends StatelessWidget {
  const EmergencyStopButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 2, 8, 8),
      child: SizedBox(
        width: double.infinity,
        height: 58,
        child: FilledButton.icon(
          onPressed: () {
            HapticFeedback.heavyImpact();
            context.read<RoverProvider>().emergencyStop();
          },
          icon: const Icon(Icons.stop_circle, size: 26),
          label: const Text(
            'EMERGENCY STOP',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
            ),
          ),
          style: FilledButton.styleFrom(
            backgroundColor: Colors.red.shade700,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
    );
  }
}
