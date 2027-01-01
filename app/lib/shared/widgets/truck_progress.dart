import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';
import '../motion/motion.dart';

/// A progress bar drawn as a road, with a truck that drives up to [value].
class TruckProgress extends StatelessWidget {
  const TruckProgress({super.key, required this.value, required this.color});

  /// From 0 to 1.
  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) => Semantics(
    value: '${(value * 100).round()}%',
    child: TweenAnimationBuilder<double>(
      tween: Tween(begin: Motion.reduced(context) ? value : 0, end: value),
      duration: const Duration(milliseconds: 1400),
      curve: Curves.easeInOutCubic,
      builder: (context, shown, _) => CustomPaint(
        size: const Size(double.infinity, 40),
        painter: _TruckPainter(shown, color),
      ),
    ),
  );
}

class _TruckPainter extends CustomPainter {
  const _TruckPainter(this.value, this.color);

  final double value;
  final Color color;

  static const double _truck = 46;

  @override
  void paint(Canvas canvas, Size size) {
    final x = (size.width - _truck) * value;
    RRect bar(double right) => RRect.fromRectAndRadius(
      Rect.fromLTRB(0, size.height - 10, right, size.height),
      const Radius.circular(5),
    );
    canvas.drawRRect(bar(size.width), Paint()..color = AppColors.line);
    canvas.drawRRect(
      bar(value >= 1 ? size.width : x + _truck / 2),
      Paint()..color = color,
    );

    canvas.save();
    canvas.translate(x, size.height - 38 - math.sin(x * 0.4).abs());
    final body = Paint()..color = color;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(0, 8, 29, 18),
        const Radius.circular(3),
      ),
      body,
    );
    // The load rises as the truck fills.
    final load = Paint()..color = AppArtColors.grain;
    for (var i = 0; i < 3; i++) {
      if (value < i * 0.3 + 0.05) break;
      canvas.drawCircle(Offset(6.0 + i * 8, 7), 5, load);
    }
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        const Rect.fromLTWH(30, 11, 15, 15),
        topRight: const Radius.circular(6),
        bottomRight: const Radius.circular(2),
      ),
      Paint()..color = AppColors.accent,
    );
    canvas.drawRect(
      const Rect.fromLTWH(36, 14, 6, 5),
      Paint()..color = AppSkyColors.noonTop,
    );
    for (final wheel in const [Offset(9, 27), Offset(36, 27)]) {
      canvas.drawCircle(wheel, 5, Paint()..color = AppColors.ink);
      canvas.drawCircle(wheel, 2, Paint()..color = AppColors.line);
      final spin = Offset.fromDirection(x / 5, 3.6);
      canvas.drawLine(
        wheel - spin,
        wheel + spin,
        Paint()
          ..color = AppColors.line
          ..strokeWidth = 1,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_TruckPainter old) =>
      old.value != value || old.color != color;
}
