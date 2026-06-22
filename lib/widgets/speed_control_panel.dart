import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/rover_provider.dart';

/// Horizontal row containing:
/// • A speed icon
/// • A labelled [Slider] (0 – 100 %, default 70 %)
/// • A numeric readout of the current value
///
/// The selected percentage is used as a multiplier on the raw joystick
/// output so the rider can cap the rover's maximum speed.
class SpeedControlPanel extends StatelessWidget {
  const SpeedControlPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<RoverProvider>();
    final pct = (p.speedPercent * 100).round();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      child: Row(
        children: [
          const Icon(Icons.speed, size: 18),
          const SizedBox(width: 4),
          Text('Speed', style: Theme.of(context).textTheme.labelLarge),
          Expanded(
            child: Slider(
              value: p.speedPercent,
              min: 0,
              max: 1,
              // 5 % increments (20 divisions over the 0-1 range).
              divisions: 20,
              label: '$pct%',
              onChanged: p.setSpeedPercent,
            ),
          ),
          SizedBox(
            width: 44,
            child: Text(
              '$pct%',
              style: Theme.of(context)
                  .textTheme
                  .labelLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }
}
