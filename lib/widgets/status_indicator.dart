import 'package:flutter/material.dart';

import '../models/connection_status.dart';

/// A small labelled dot that reflects the current [ConnectionStatus].
///
/// The dot pulses (fades in/out) while the state is [ConnectionStatus.connecting]
/// to give clear visual feedback that a connection attempt is in progress.
class StatusIndicator extends StatelessWidget {
  final ConnectionStatus status;

  const StatusIndicator({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _StatusDot(
          color: status.color,
          animate: status == ConnectionStatus.connecting,
        ),
        const SizedBox(width: 6),
        Text(
          status.label,
          style: TextStyle(
            color: status.color,
            fontWeight: FontWeight.w600,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}

/// Coloured circle that optionally pulses.
class _StatusDot extends StatefulWidget {
  final Color color;
  final bool animate;

  const _StatusDot({required this.color, required this.animate});

  @override
  State<_StatusDot> createState() => _StatusDotState();
}

class _StatusDotState extends State<_StatusDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..repeat(reverse: true);
    _opacity = Tween<double>(begin: 0.25, end: 1.0).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dot = Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: widget.color,
        boxShadow: [
          BoxShadow(
            color: widget.color.withValues(alpha: 0.55),
            blurRadius: 5,
            spreadRadius: 1,
          ),
        ],
      ),
    );

    return widget.animate
        ? FadeTransition(opacity: _opacity, child: dot)
        : dot;
  }
}
