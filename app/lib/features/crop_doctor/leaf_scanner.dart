import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';
import '../../shared/motion/looping.dart';

/// Camera corners that breathe and a beam that sweeps up and down, over the
/// leaf or its photo. Decoration only.
class LeafScanner extends StatelessWidget {
  const LeafScanner({super.key, this.color = AppColors.primary});

  final Color color;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Looping(
      period: const Duration(milliseconds: 2600),
      rest: 0.25,
      builder: (context, t, _) =>
          CustomPaint(size: Size.infinite, painter: _ScannerPainter(t, color)),
    ),
  );
}

class _ScannerPainter extends CustomPainter {
  const _ScannerPainter(this.t, this.color);

  final double t;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final inset = 18 + 4 * math.sin(t * math.pi * 2);
    final frame = (Offset.zero & size).deflate(inset);
    final corner = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    const arm = 24.0;
    for (final (o, dx, dy) in [
      (frame.topLeft, arm, arm),
      (frame.topRight, -arm, arm),
      (frame.bottomLeft, arm, -arm),
      (frame.bottomRight, -arm, -arm),
    ]) {
      canvas.drawPath(
        Path()
          ..moveTo(o.dx + dx, o.dy)
          ..lineTo(o.dx, o.dy)
          ..lineTo(o.dx, o.dy + dy),
        corner,
      );
    }

    final y =
        frame.top + frame.height * (0.5 - 0.5 * math.cos(t * math.pi * 2));
    final down = t < 0.5;
    final trail = Rect.fromLTRB(
      frame.left,
      down ? y - 44 : y,
      frame.right,
      down ? y : y + 44,
    );
    canvas.save();
    canvas.clipRect(frame);
    canvas.drawRect(
      trail,
      Paint()
        ..shader = LinearGradient(
          begin: down ? Alignment.topCenter : Alignment.bottomCenter,
          end: down ? Alignment.bottomCenter : Alignment.topCenter,
          colors: [color.withValues(alpha: 0), color.withValues(alpha: 0.35)],
        ).createShader(trail),
    );
    canvas.drawLine(
      Offset(frame.left, y),
      Offset(frame.right, y),
      Paint()
        ..color = color
        ..strokeWidth = 3,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ScannerPainter old) => old.t != t || old.color != color;
}
