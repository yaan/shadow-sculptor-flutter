import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'theme.dart';

/// Rotary turntable dial: drag around its centre to rotate (0..360 deg),
/// optional magnetic 15 deg snap, selectionClick haptic on each 15 deg detent.
class TurntableDial extends StatefulWidget {
  final double angle;
  final bool enabled;
  final bool snapEnabled;
  final ValueChanged<double> onAngleChange;
  final VoidCallback? onDetentTick;

  const TurntableDial({
    super.key,
    required this.angle,
    required this.enabled,
    required this.snapEnabled,
    required this.onAngleChange,
    this.onDetentTick,
  });

  @override
  State<TurntableDial> createState() => _TurntableDialState();
}

class _TurntableDialState extends State<TurntableDial> {
  static const double _snapStep = 15.0;
  static const double _snapWindow = 4.0;

  double _raw = 0.0;
  double _lastTouchAngle = 0.0;
  int _lastTick = 0;

  double _touchAngle(Offset p, Size size) {
    return math.atan2(p.dy - size.height / 2.0, p.dx - size.width / 2.0) *
        180.0 /
        math.pi;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onPanStart: widget.enabled
              ? (details) {
                  _raw = widget.angle;
                  _lastTouchAngle = _touchAngle(details.localPosition, size);
                  _lastTick = (widget.angle / _snapStep).round() % 24;
                }
              : null,
          onPanUpdate: widget.enabled
              ? (details) {
                  final a = _touchAngle(details.localPosition, size);
                  var d = a - _lastTouchAngle;
                  if (d > 180.0) d -= 360.0;
                  if (d < -180.0) d += 360.0;
                  _lastTouchAngle = a;
                  _raw += d;
                  var v = ((_raw % 360.0) + 360.0) % 360.0;
                  if (widget.snapEnabled) {
                    final n = (v / _snapStep).round();
                    if ((v - n * _snapStep).abs() <= _snapWindow) {
                      v = (n * _snapStep) % 360.0;
                    }
                  }
                  final tick = (v / _snapStep).round() % 24;
                  if (tick != _lastTick) {
                    _lastTick = tick;
                    HapticFeedback.selectionClick();
                    widget.onDetentTick?.call();
                  }
                  widget.onAngleChange(v);
                }
              : null,
          child: CustomPaint(
            painter: _TurntableDialPainter(
              angle: widget.angle,
              enabled: widget.enabled,
            ),
            size: Size.infinite,
          ),
        );
      },
    );
  }
}

class _TurntableDialPainter extends CustomPainter {
  final double angle;
  final bool enabled;

  const _TurntableDialPainter({required this.angle, required this.enabled});

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2.0, size.height / 2.0);
    final r = math.min(size.width, size.height) / 2.0 - 12.0;
    final alpha = enabled ? 1.0 : 0.4;

    canvas.drawCircle(c, r + 4.0, Paint()..color = Workshop.night);
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = const RadialGradient(
          colors: [Workshop.walnutLight, Workshop.walnut],
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..color = Workshop.brass.withValues(alpha: alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );

    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(angle * math.pi / 180.0);

    for (var i = 0; i < 24; i++) {
      final a = (i * 15.0 - 90.0) * math.pi / 180.0;
      final major = i % 6 == 0;
      final inner = r * (major ? 0.74 : 0.84);
      canvas.drawLine(
        Offset(math.cos(a) * inner, math.sin(a) * inner),
        Offset(math.cos(a) * r * 0.94, math.sin(a) * r * 0.94),
        Paint()
          ..color = Workshop.brass.withValues(alpha: alpha * (major ? 1.0 : 0.7))
          ..strokeWidth = major ? 2.5 : 1.5,
      );
    }

    final knobCenter = Offset(0.0, -r * 0.5);
    canvas.drawCircle(
      knobCenter,
      r * 0.22,
      Paint()..color = Workshop.brassDark.withValues(alpha: alpha),
    );
    canvas.drawCircle(
      knobCenter,
      r * 0.16,
      Paint()..color = Workshop.brass.withValues(alpha: alpha),
    );
    canvas.drawCircle(
      Offset.zero,
      r * 0.1,
      Paint()..color = Workshop.night.withValues(alpha: 0.6),
    );
    canvas.restore();

    // Fixed index marker at the top
    final marker = Path()
      ..moveTo(c.dx, c.dy - r - 1.0)
      ..lineTo(c.dx - 5.0, c.dy - r - 9.0)
      ..lineTo(c.dx + 5.0, c.dy - r - 9.0)
      ..close();
    canvas.drawPath(
      marker,
      Paint()..color = Workshop.lantern.withValues(alpha: alpha),
    );
  }

  @override
  bool shouldRepaint(_TurntableDialPainter old) =>
      old.angle != angle || old.enabled != enabled;
}
