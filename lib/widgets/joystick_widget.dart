import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// A virtual on-screen joystick for differential-drive rover control.
///
/// The joystick base is a fixed circle; the thumb moves within it in
/// response to touch/drag gestures.  When the user lifts their finger
/// the thumb snaps back to centre and [onReleased] is invoked.
///
/// Output axes
/// ───────────
/// Both values are normalised to **[−1, 1]**:
/// • `x` – horizontal:  −1 = full left,    +1 = full right
/// • `y` – vertical:    −1 = full reverse, +1 = full forward
///
/// The Y axis is inverted internally (screen Y grows downward, but we
/// want "up = forward").
class JoystickWidget extends StatefulWidget {
  /// Called every frame while the joystick is being held.
  final void Function(double x, double y) onChanged;

  /// Called once when the user releases the joystick.
  final VoidCallback? onReleased;

  /// Diameter of the outer base circle in logical pixels.
  final double size;

  const JoystickWidget({
    super.key,
    required this.onChanged,
    this.onReleased,
    this.size = 220,
  });

  @override
  State<JoystickWidget> createState() => _JoystickWidgetState();
}

class _JoystickWidgetState extends State<JoystickWidget> {
  Offset _thumb = Offset.zero;
  bool _active = false;

  // ── Geometry helpers ──────────────────────────────────────────────────────

  double get _baseR => widget.size / 2;
  double get _thumbR => widget.size / 5.5;
  double get _maxTravel => _baseR - _thumbR;

  // ── Gesture handlers ──────────────────────────────────────────────────────

  void _onStart(DragStartDetails d) {
    HapticFeedback.selectionClick();
    _update(d.localPosition);
  }

  void _onUpdate(DragUpdateDetails d) => _update(d.localPosition);

  void _update(Offset local) {
    // Compute delta from the widget centre.
    final delta = local - Offset(_baseR, _baseR);
    final dist = delta.distance;

    // Clamp the thumb inside the base circle.
    final clamped =
        dist > _maxTravel ? delta * (_maxTravel / dist) : delta;

    setState(() {
      _thumb = clamped;
      _active = true;
    });

    // Normalise to [−1, 1].  Invert Y so "up" maps to positive forward.
    widget.onChanged(clamped.dx / _maxTravel, -clamped.dy / _maxTravel);
  }

  void _release() {
    HapticFeedback.lightImpact();
    setState(() {
      _thumb = Offset.zero;
      _active = false;
    });
    widget.onReleased?.call();
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return GestureDetector(
      onPanStart: _onStart,
      onPanUpdate: _onUpdate,
      onPanEnd: (_) => _release(),
      onPanCancel: _release,
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // ── Outer base circle ──────────────────────────────────────────
            Container(
              width: widget.size,
              height: widget.size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: cs.surfaceContainerHighest.withValues(alpha: 0.40),
                border: Border.all(
                  color: _active
                      ? cs.primary.withValues(alpha: 0.70)
                      : cs.outline.withValues(alpha: 0.30),
                  width: 2.5,
                ),
              ),
            ),

            // ── Crosshair + inner ring ─────────────────────────────────────
            SizedBox(
              width: widget.size,
              height: widget.size,
              child: CustomPaint(
                painter: _CrosshairPainter(
                  color: cs.outline.withValues(alpha: 0.18),
                ),
              ),
            ),

            // ── Cardinal direction arrow labels ────────────────────────────
            ..._arrows(cs),

            // ── Moveable thumb ─────────────────────────────────────────────
            Transform.translate(
              offset: _thumb,
              child: Container(
                width: _thumbR * 2,
                height: _thumbR * 2,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      _active ? cs.primary : cs.primaryContainer,
                      (_active ? cs.primary : cs.primaryContainer)
                          .withValues(alpha: 0.45),
                    ],
                  ),
                  boxShadow: _active
                      ? [
                          BoxShadow(
                            color: cs.primary.withValues(alpha: 0.55),
                            blurRadius: 20,
                            spreadRadius: 4,
                          ),
                        ]
                      : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Small arrow labels at the four cardinal directions.
  List<Widget> _arrows(ColorScheme cs) {
    final style = TextStyle(
      color: cs.outline.withValues(alpha: 0.35),
      fontSize: 16,
      height: 1.0,
    );
    // Offset so the arrow sits just inside the base circle edge.
    final p = _thumbR + 4.0;

    return [
      Positioned(top: p, left: 0, right: 0,
          child: Center(child: Text('▲', style: style))),
      Positioned(bottom: p, left: 0, right: 0,
          child: Center(child: Text('▼', style: style))),
      Positioned(left: p, top: 0, bottom: 0,
          child: Center(child: Text('◀', style: style))),
      Positioned(right: p, top: 0, bottom: 0,
          child: Center(child: Text('▶', style: style))),
    ];
  }
}

// ── Crosshair painter ──────────────────────────────────────────────────────

/// Draws two perpendicular guide lines and an inner reference ring.
class _CrosshairPainter extends CustomPainter {
  final Color color;
  const _CrosshairPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width / 2;
    const margin = 8.0;

    // Vertical guide.
    canvas.drawLine(Offset(cx, cy - r + margin), Offset(cx, cy + r - margin), paint);
    // Horizontal guide.
    canvas.drawLine(Offset(cx - r + margin, cy), Offset(cx + r - margin, cy), paint);
    // Inner reference circle (≈ 35 % of radius).
    canvas.drawCircle(Offset(cx, cy), r * 0.35, paint);
  }

  @override
  bool shouldRepaint(_CrosshairPainter old) => old.color != color;
}
