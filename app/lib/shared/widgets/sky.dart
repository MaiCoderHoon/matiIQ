import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';
import '../motion/looping.dart';
import 'living_art.dart';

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

/// A glowing sun and drifting clouds. Decoration only.
class LivingSky extends StatelessWidget {
  const LivingSky({
    super.key,
    this.time = SkyTime.dawn,
    this.birds = false,
    this.sunSize = 96,
  });

  final SkyTime time;
  final double sunSize;

  /// Off behind text: a dark bird crossing a title is hard to read past.
  final bool birds;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: ClipRect(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [time.top, time.low],
          ),
        ),
        child: LayoutBuilder(
          builder: (context, box) => Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: box.maxWidth * 0.8 - sunSize / 2,
                top: box.maxHeight * 0.34 - sunSize / 2,
                child: GlowingSun(size: sunSize),
              ),
              Positioned.fill(
                child: DriftingClouds(
                  width: box.maxWidth,
                  opacity: birds ? 1 : 0.5,
                ),
              ),
              if (birds)
                Positioned.fill(
                  child: Looping(
                    period: const Duration(seconds: 24),
                    rest: 0.3,
                    builder: (context, t, _) =>
                        CustomPaint(painter: _BirdsPainter(t)),
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// The sun inside a halo that slowly swells and fades.
class GlowingSun extends StatelessWidget {
  const GlowingSun({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) => Looping(
    period: const Duration(seconds: 5),
    child: ArtImage(Art.sun, width: size),
    builder: (context, t, sun) {
      final swell = 0.5 + 0.5 * math.sin(t * math.pi * 2);
      return Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: Transform.scale(
              scale: 1.7 + 0.35 * swell,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppSkyColors.sun.withValues(alpha: 0.35 + 0.15 * swell),
                      AppSkyColors.sun.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          sun!,
        ],
      );
    },
  );
}

/// Three clouds crossing at their own speeds; the nearer, the faster.
class DriftingClouds extends StatelessWidget {
  const DriftingClouds({
    super.key,
    required this.width,
    this.scale = 1,
    this.opacity = 1,
  });

  final double width;
  final double scale;

  /// Less than 1 behind text.
  final double opacity;

  static const _clouds = [
    (Art.cloudSmall, 62.0, 0.04, 0.72, 1),
    (Art.cloudTall, 84.0, 0.14, 0.02, 1),
    (Art.cloudWide, 104.0, 0.36, 0.42, 2),
  ];

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => Looping(
      period: const Duration(seconds: 70),
      rest: 0.1,
      builder: (context, t, _) => Stack(
        clipBehavior: Clip.none,
        children: [
          for (final (art, size, y, from, laps) in _clouds)
            Positioned(
              top: box.maxHeight * y,
              left: 0,
              child: Transform.translate(
                offset: Offset(
                  -size * scale +
                      (width + size * scale) * ((t * laps + from) % 1),
                  0,
                ),
                child: ArtImage(art, width: size * scale, opacity: opacity),
              ),
            ),
        ],
      ),
    ),
  );
}

class _BirdsPainter extends CustomPainter {
  _BirdsPainter(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppSkyColors.bird
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 4; i++) {
      final p = (t + i * 0.025) % 1;
      final flap = math.sin(t * math.pi * 40 + i) * 3;
      final o = Offset(
        -30 + (size.width + 60) * p,
        size.height * (0.28 + 0.05 * (i % 3)) +
            math.sin(p * math.pi * 4 + i) * 6,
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
  bool shouldRepaint(_BirdsPainter old) => old.t != t;
}
