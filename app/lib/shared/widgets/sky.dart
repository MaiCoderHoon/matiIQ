import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';
import '../motion/looping.dart';

/// The time of day a [LivingSky] is painted for.
enum SkyTime {
  dawn(AppSkyColors.dawnTop, AppSkyColors.dawnLow),
  noon(AppSkyColors.noonTop, AppSkyColors.noonLow),
  dusk(AppSkyColors.duskTop, AppSkyColors.duskLow);

  const SkyTime(this.top, this.low);
  final Color top;
  final Color low;

  static SkyTime of(DateTime now) => switch (now.hour) {
    >= 10 && < 16 => noon,
    >= 16 || < 5 => dusk,
    _ => dawn,
  };
}

/// A sun with turning rays, drifting clouds and a few birds. Decoration only.
class LivingSky extends StatelessWidget {
  const LivingSky({super.key, this.time = SkyTime.dawn, this.birds = false});

  final SkyTime time;

  /// Off behind text: a dark bird crossing a title is hard to read past.
  final bool birds;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Looping(
      period: const Duration(seconds: 24),
      rest: 0.3,
      builder: (context, t, _) => CustomPaint(
        painter: _SkyPainter(t, time, birds),
        size: Size.infinite,
      ),
    ),
  );
}

class _SkyPainter extends CustomPainter {
  _SkyPainter(this.t, this.time, this.birds);

  final bool birds;
  final double t;
  final SkyTime time;

  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    canvas.clipRect(box);
    canvas.drawRect(
      box,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [time.top, time.low],
        ).createShader(box),
    );
    _sun(canvas, Offset(size.width * 0.80, size.height * 0.34), 20);
    _cloud(canvas, size, (t + 0.05) % 1, 0.22, 1.0);
    _cloud(canvas, size, (t * 2 + 0.45) % 1, 0.46, 0.7);
    _cloud(canvas, size, (t + 0.7) % 1, 0.12, 0.5);
    if (birds) _birds(canvas, size);
  }

  void _sun(Canvas canvas, Offset c, double r) {
    final pulse = 1 + 0.12 * math.sin(t * math.pi * 8);
    canvas.drawCircle(
      c,
      r * 1.9 * pulse,
      Paint()..color = AppSkyColors.sunGlow,
    );
    final ray = Paint()
      ..color = AppSkyColors.sun
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 12; i++) {
      final a = i * math.pi / 6 + t * math.pi * 2;
      final dir = Offset(math.cos(a), math.sin(a));
      final long = i.isEven ? 11 : 7;
      canvas.drawLine(c + dir * (r + 5), c + dir * (r + 5 + long * pulse), ray);
    }
    canvas.drawCircle(c, r, Paint()..color = AppSkyColors.sun);
  }

  void _cloud(Canvas canvas, Size size, double p, double y, double scale) {
    final x = -70 + (size.width + 140) * p;
    final o = Offset(x, size.height * y);
    final path = Path()
      ..addOval(Rect.fromCircle(center: o, radius: 14 * scale))
      ..addOval(
        Rect.fromCircle(center: o + Offset(18, -7) * scale, radius: 18 * scale),
      )
      ..addOval(
        Rect.fromCircle(center: o + Offset(38, 0) * scale, radius: 13 * scale),
      )
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(o.dx - 12 * scale, o.dy, 62 * scale, 14 * scale),
          Radius.circular(8 * scale),
        ),
      );
    canvas.drawPath(path, Paint()..color = AppSkyColors.cloud);
  }

  void _birds(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppSkyColors.bird
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    final flap = math.sin(t * math.pi * 40) * 3;
    for (var i = 0; i < 3; i++) {
      final p = (t * 1.5 + i * 0.03) % 1;
      final o = Offset(
        -30 + (size.width + 60) * p,
        size.height * (0.28 + 0.06 * i) + math.sin(p * math.pi * 4 + i) * 6,
      );
      canvas.drawPath(
        Path()
          ..moveTo(o.dx - 6, o.dy - flap)
          ..quadraticBezierTo(o.dx - 2, o.dy - 3, o.dx, o.dy)
          ..quadraticBezierTo(o.dx + 2, o.dy - 3, o.dx + 6, o.dy - flap),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_SkyPainter old) => old.t != t || old.time != time;
}
