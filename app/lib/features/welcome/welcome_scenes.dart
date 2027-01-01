import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';
import '../../shared/motion/looping.dart';
import '../../shared/widgets/living_art.dart';
import '../../shared/widgets/sky.dart';

/// The moving picture on one welcome page.
enum WelcomeScene {
  speak([
    Art.farmer,
    Art.hills,
    Art.paddy,
    Art.paddyLeft,
    Art.coin,
    Art.cloudTall,
  ]),
  sell([Art.stallA, Art.stallB, Art.stallC]),
  pool([Art.tractor, Art.houseA, Art.houseB, Art.houseC]);

  const WelcomeScene(this.art);

  /// What to load before the page is first seen.
  final List<Art> art;
}

const double _stageWidth = 360;
const double _stageHeight = 320;

/// Sets out [scene] on a 360 x 320 stage scaled to its box. [delta] is how far
/// the page is from the centre (-1 to 1): near and far layers slide at
/// different speeds, and the page's own parts arrive as it reaches 0.
class WelcomeSceneView extends StatelessWidget {
  const WelcomeSceneView({super.key, required this.scene, required this.delta});

  final WelcomeScene scene;
  final double delta;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Stack(
      fit: StackFit.expand,
      children: [
        LayoutBuilder(
          builder: (context, box) => Transform.translate(
            offset: Offset(-delta * 30, 0),
            child: DriftingClouds(width: box.maxWidth, scale: 1.25),
          ),
        ),
        FittedBox(
          alignment: Alignment.bottomCenter,
          child: SizedBox(
            width: _stageWidth,
            height: _stageHeight,
            child: switch (scene) {
              WelcomeScene.speak => _Speak(delta),
              WelcomeScene.sell => _Sell(delta),
              WelcomeScene.pool => _Pool(delta),
            },
          ),
        ),
      ],
    ),
  );
}

/// 0 while the page is a full swipe away, 1 when it is centred.
double _shown(double delta) => (1 - delta.abs() * 1.4).clamp(0.0, 1.0);

/// [shown] starting [lag] later, with a little overshoot.
double _pop(double shown, [double lag = 0]) =>
    Curves.easeOutBack.transform(((shown - lag) / (1 - lag)).clamp(0.0, 1.0));

double _wave(double t, [double phase = 0]) =>
    math.sin((t + phase) * math.pi * 2);

/// One layer of a scene. A bigger [depth] is nearer, so it slides further.
class _Layer extends StatelessWidget {
  const _Layer(this.delta, this.depth, {required this.children});

  final double delta;
  final double depth;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Positioned.fill(
    child: Transform.translate(
      offset: Offset(-delta * 120 * depth, 0),
      child: Stack(clipBehavior: Clip.none, children: children),
    ),
  );
}

/// The hills with a field in front, wider than the stage so that a wide phone
/// and a swipe never show where they end.
class _Land extends StatelessWidget {
  const _Land(this.delta, {this.horizon = 250});

  final double delta;

  /// Where the hills meet the field.
  final double horizon;

  static const double _width = 1150;

  @override
  Widget build(BuildContext context) {
    final hills = _width * Art.hills.ratio;
    return _Layer(
      delta,
      0.3,
      children: [
        Positioned(
          left: (_stageWidth - _width) / 2,
          top: horizon - hills,
          child: const ArtImage(Art.hills, width: _width),
        ),
        Positioned(
          left: (_stageWidth - _width) / 2,
          width: _width,
          top: horizon - 1,
          bottom: -2,
          child: const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [AppArtColors.fieldSun, AppArtColors.fieldShade],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// A farmer talks: rings of sound spread out and his questions float up.
class _Speak extends StatelessWidget {
  const _Speak(this.delta);

  final double delta;

  @override
  Widget build(BuildContext context) {
    final shown = _shown(delta);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        _Land(delta, horizon: 262),
        _Layer(
          delta,
          0.4,
          children: [
            Positioned.fill(
              child: Looping(
                period: const Duration(seconds: 4),
                builder: (context, t, _) =>
                    CustomPaint(painter: _SoundPainter(t, shown)),
              ),
            ),
          ],
        ),
        _Layer(
          delta,
          0.8,
          children: const [
            Positioned(
              left: -34,
              bottom: -14,
              child: LivingArt(Art.paddyLeft, width: 128, warp: Warps.sway),
            ),
            Positioned(
              right: -36,
              bottom: -14,
              child: LivingArt(
                Art.paddy,
                width: 128,
                warp: Warps.sway,
                period: Duration(seconds: 5),
              ),
            ),
          ],
        ),
        _Layer(
          delta,
          1,
          children: [
            Positioned(
              left: 42,
              bottom: -6,
              child: Transform.scale(
                scale: 0.9 + 0.1 * _pop(shown),
                alignment: Alignment.bottomCenter,
                child: Looping(
                  period: const Duration(seconds: 7),
                  child: const LivingArt(
                    Art.farmer,
                    width: 276,
                    warp: Warps.talk,
                    period: Duration(seconds: 4),
                  ),
                  // A breath and a slight nod.
                  builder: (context, t, farmer) => Transform(
                    alignment: Alignment.bottomCenter,
                    transform: Matrix4.rotationZ(0.010 * _wave(t))
                      ..scaleByDouble(1, 1 + 0.006 * _wave(t * 2), 1, 1),
                    child: farmer,
                  ),
                ),
              ),
            ),
          ],
        ),
        for (final (x, y, phase, child) in const [
          (12.0, 66.0, 0.0, ArtImage(Art.coin, width: 38)),
          (284.0, 30.0, 0.35, ArtImage(Art.paddy, width: 46)),
          (290.0, 140.0, 0.7, _RainCloud()),
        ])
          _Layer(
            delta,
            1.6 + phase,
            children: [
              Positioned(
                left: x,
                top: y,
                child: Transform.scale(
                  scale: _pop(shown, phase * 0.3),
                  child: _Bubble(phase: phase, child: child),
                ),
              ),
            ],
          ),
      ],
    );
  }
}

/// A glassy bubble that bobs.
class _Bubble extends StatelessWidget {
  const _Bubble({required this.phase, required this.child});

  final double phase;
  final Widget child;

  @override
  Widget build(BuildContext context) => Looping(
    period: const Duration(seconds: 5),
    child: Container(
      width: 62,
      height: 62,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          center: const Alignment(-0.4, -0.5),
          radius: 1.1,
          colors: [
            AppColors.surface,
            AppColors.surface.withValues(alpha: 0.82),
          ],
        ),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 14,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: child,
    ),
    builder: (context, t, bubble) => Transform.translate(
      offset: Offset(3 * _wave(t, phase), 7 * _wave(t, phase + 0.25)),
      child: bubble,
    ),
  );
}

class _RainCloud extends StatelessWidget {
  const _RainCloud();

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 48,
    height: 42,
    child: Stack(
      children: [
        Positioned.fill(
          child: Looping(
            period: const Duration(milliseconds: 900),
            builder: (context, t, _) => CustomPaint(painter: _RainPainter(t)),
          ),
        ),
        const ArtImage(Art.cloudTall, width: 48),
      ],
    ),
  );
}

class _RainPainter extends CustomPainter {
  const _RainPainter(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i < 5; i++) {
      final fall = (t + i * 0.37) % 1;
      final x = 9.0 + i * 7.5;
      final y = 20 + 18 * fall;
      canvas.drawLine(
        Offset(x, y),
        Offset(x - 1.5, y + 5),
        Paint()
          ..color = AppArtColors.rain.withValues(alpha: 1 - fall * 0.8)
          ..strokeWidth = 1.6
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(_RainPainter old) => old.t != t;
}

class _SoundPainter extends CustomPainter {
  const _SoundPainter(this.t, this.shown);

  final double t;
  final double shown;

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i < 4; i++) {
      final p = (t + i / 4) % 1;
      canvas.drawCircle(
        const Offset(178, 176),
        96 + 120 * p * shown,
        Paint()
          ..color = AppColors.surface.withValues(alpha: 0.75 * (1 - p) * shown)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5 - 3.5 * p,
      );
    }
  }

  @override
  bool shouldRepaint(_SoundPainter old) => old.t != t || old.shown != shown;
}

/// Three mandis side by side; the one that pays most has the most coins.
class _Sell extends StatelessWidget {
  const _Sell(this.delta);

  final double delta;

  @override
  Widget build(BuildContext context) {
    final shown = _shown(delta);
    Widget stall(Art art, double width, double lag) => Transform.scale(
      scale: _pop(shown, lag),
      alignment: Alignment.bottomCenter,
      child: ArtImage(art, width: width),
    );
    Widget stack(int coins, double lag, {double width = 34}) => SizedBox(
      width: width,
      height: 120,
      child: CustomPaint(
        painter: _CoinStackPainter(
          coins,
          ((shown - lag) / (1 - lag)).clamp(0.0, 1.0),
        ),
      ),
    );

    return Stack(
      clipBehavior: Clip.none,
      children: [
        _Layer(
          delta,
          0.15,
          children: const [
            Positioned(left: 125, top: 8, child: GlowingSun(size: 110)),
          ],
        ),
        _Land(delta, horizon: 222),
        _Layer(
          delta,
          0.6,
          children: [
            Positioned(left: -4, bottom: 62, child: stall(Art.stallA, 124, 0)),
            Positioned(
              right: -8,
              bottom: 62,
              child: stall(Art.stallB, 140, 0.1),
            ),
            Positioned(left: 16, bottom: 48, child: stack(3, 0.2)),
            Positioned(right: 22, bottom: 48, child: stack(6, 0.25)),
          ],
        ),
        _Layer(
          delta,
          1,
          children: [
            Positioned(
              left: 66,
              bottom: 18,
              child: stall(Art.stallC, 228, 0.15),
            ),
            Positioned(left: 82, bottom: 8, child: stack(11, 0.35, width: 42)),
            Positioned(left: 236, bottom: 8, child: stack(13, 0.4, width: 42)),
            Positioned(
              left: 153,
              top: 52,
              child: Transform.scale(
                scale: _pop(shown, 0.3),
                child: const _SpinningCoin(size: 54),
              ),
            ),
          ],
        ),
        _Layer(
          delta,
          1.6,
          children: [
            Positioned.fill(
              child: Looping(
                period: const Duration(seconds: 6),
                rest: 0.15,
                builder: (context, t, _) => Stack(
                  clipBehavior: Clip.none,
                  children: [
                    for (var i = 0; i < 8; i++)
                      _falling(i, (t * 2 + i * 0.37) % 1, t, shown),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _falling(int i, double p, double t, double shown) {
    final size = 15.0 + (i % 3) * 5;
    // Small at both ends of the fall, so a coin never blinks in or out.
    final life = (math.sin(p * math.pi) * 2.2).clamp(0.0, 1.0) * shown;
    return Positioned(
      left: 20 + (i * 83) % 310,
      top: -16 + 262 * p * p,
      child: Transform(
        alignment: Alignment.center,
        transform: Matrix4.rotationZ(0.5 * _wave(t, i / 8))
          ..scaleByDouble(life * math.cos(t * math.pi * 10 + i), life, 1, 1),
        child: ArtImage(Art.coin, width: size),
      ),
    );
  }
}

/// A coin that hops and turns on its edge.
class _SpinningCoin extends StatelessWidget {
  const _SpinningCoin({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) => Looping(
    period: const Duration(seconds: 4),
    child: ArtImage(Art.coin, width: size),
    builder: (context, t, coin) => Transform.translate(
      offset: Offset(0, -10 * _wave(t * 2).abs()),
      child: Transform(
        alignment: Alignment.center,
        transform: Matrix4.identity()
          ..setEntry(3, 2, 0.002)
          ..rotateY(math.pi * 2 * Curves.easeInOutCubic.transform(t)),
        child: coin,
      ),
    ),
  );
}

/// Gold coins piled up. [built] drops them on one by one.
class _CoinStackPainter extends CustomPainter {
  const _CoinStackPainter(this.coins, this.built);

  final int coins;
  final double built;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final oval = w * 0.34;
    final thick = w * 0.15;
    final side = Paint()
      ..shader = const LinearGradient(
        colors: [
          AppArtColors.goldDark,
          AppArtColors.goldLight,
          AppArtColors.gold,
          AppArtColors.goldDark,
        ],
        stops: [0, 0.28, 0.6, 1],
      ).createShader(Offset.zero & size);
    final rim = Paint()
      ..color = AppArtColors.goldDark
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.7;

    if (built > 0) {
      canvas.drawOval(
        Rect.fromLTWH(-3, size.height - oval * 0.8, w + 9, oval),
        Paint()
          ..color = AppColors.ink.withValues(alpha: 0.35 * built)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
      );
    }
    for (var i = 0; i < coins; i++) {
      final p = (built * (coins + 2) - i) / 3;
      if (p <= 0) break;
      final drop = (1 - Curves.easeIn.transform(p.clamp(0.0, 1.0))) * 60;
      // Hand piled: no two coins sit quite square.
      final x = math.sin(i * 2.4) * w * 0.035;
      final top = size.height - oval - thick * (i + 1) - drop;
      final face = Rect.fromLTWH(x, top, w, oval);
      final foot = face.shift(Offset(0, thick));
      canvas.drawPath(
        Path()
          ..addArc(foot, 0, math.pi)
          ..lineTo(face.left, face.center.dy)
          ..lineTo(face.right, face.center.dy)
          ..close(),
        side,
      );
      canvas.drawArc(foot, 0, math.pi, false, rim);
      canvas.drawOval(
        face,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppArtColors.goldLight, AppArtColors.gold],
          ).createShader(face),
      );
      canvas.drawOval(face.deflate(w * 0.07), rim);
      canvas.drawOval(face, rim);
    }
  }

  @override
  bool shouldRepaint(_CoinStackPainter old) =>
      old.coins != coins || old.built != built;
}

/// The village's sacks ride to market: the houses pass by behind a tractor.
class _Pool extends StatelessWidget {
  const _Pool(this.delta);

  final double delta;

  /// The row of houses repeats after this far.
  static const double _street = 800;

  @override
  Widget build(BuildContext context) {
    final shown = _shown(delta);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        _Land(delta, horizon: 226),
        _Layer(
          delta,
          0.5,
          children: [
            Positioned.fill(
              child: Looping(
                period: const Duration(seconds: 26),
                rest: 0.02,
                child: const _Street(),
                builder: (context, t, street) => Stack(
                  clipBehavior: Clip.none,
                  children: [
                    for (final turn in const [-1, 0, 1])
                      Positioned(
                        left: (turn - t) * _street + 20,
                        bottom: 72,
                        width: _street,
                        height: 150,
                        child: street!,
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
        Positioned(
          left: -400,
          right: -400,
          bottom: -2,
          height: 72,
          child: Looping(
            period: const Duration(seconds: 3),
            builder: (context, t, _) => CustomPaint(painter: _RoadPainter(t)),
          ),
        ),
        Positioned(
          left: 46,
          bottom: 10,
          // Drives in from the left as the page arrives.
          child: Transform.translate(
            offset: Offset(
              -(1 - Curves.easeOutCubic.transform(shown)) * 380,
              0,
            ),
            child: const _DrivingTractor(width: 272),
          ),
        ),
      ],
    );
  }
}

class _Street extends StatelessWidget {
  const _Street();

  @override
  Widget build(BuildContext context) => const Stack(
    clipBehavior: Clip.none,
    children: [
      Positioned(left: 0, bottom: 4, child: ArtImage(Art.houseB, width: 236)),
      Positioned(left: 262, bottom: 0, child: ArtImage(Art.houseA, width: 250)),
      Positioned(left: 536, bottom: 4, child: ArtImage(Art.houseC, width: 250)),
    ],
  );
}

/// The tractor shakes on its springs, over its shadow, and raises dust.
class _DrivingTractor extends StatelessWidget {
  const _DrivingTractor({required this.width});

  final double width;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    height: width * Art.tractor.ratio,
    child: Looping(
      period: const Duration(seconds: 3),
      child: ArtImage(Art.tractor, width: width),
      builder: (context, t, tractor) => Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(child: CustomPaint(painter: _DustPainter(t))),
          Transform(
            alignment: Alignment.bottomCenter,
            transform: Matrix4.translationValues(0, 1.1 * _wave(t * 11), 0)
              ..rotateZ(0.006 * _wave(t * 4) + 0.003 * _wave(t * 9)),
            child: tractor,
          ),
        ],
      ),
    ),
  );
}

class _DustPainter extends CustomPainter {
  const _DustPainter(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    canvas.drawOval(
      Rect.fromLTWH(w * 0.05, h * 0.9, w * 0.93, h * 0.14),
      Paint()
        ..color = AppColors.ink.withValues(alpha: 0.38)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    void puff(Offset o, double r, Color color, double alpha) {
      final box = Rect.fromCircle(center: o, radius: r);
      canvas.drawCircle(
        o,
        r,
        Paint()
          ..shader = RadialGradient(
            colors: [
              color.withValues(alpha: alpha),
              color.withValues(alpha: 0),
            ],
          ).createShader(box),
      );
    }

    for (var i = 0; i < 12; i++) {
      final p = (t * 3 + i / 12) % 1;
      final wheel = i.isEven ? 0.09 : 0.36;
      puff(
        Offset(w * wheel - 75 * p, h * 0.95 - 24 * p - 5 * (i % 3)),
        8 + 24 * p,
        AppArtColors.dust,
        0.55 * (1 - p) * (p * 6).clamp(0.0, 1.0),
      );
    }
    // Smoke from the exhaust pipe.
    for (var i = 0; i < 6; i++) {
      final p = (t * 2 + i / 6) % 1;
      puff(
        Offset(w * 0.785 - 50 * p, h * 0.13 - 30 * p),
        3 + 13 * p,
        AppColors.inkSecondary,
        0.4 * (1 - p),
      );
    }
  }

  @override
  bool shouldRepaint(_DustPainter old) => old.t != t;
}

/// A dirt road running past: wheel tracks, pebbles and a grassy verge.
class _RoadPainter extends CustomPainter {
  const _RoadPainter(this.t);

  final double t;

  static const double _repeat = 180;

  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    canvas.clipRect(box.inflate(8));
    canvas.drawRect(
      box,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppArtColors.roadFar, AppArtColors.roadNear],
        ).createShader(box),
    );
    for (final (y, thick) in const [(0.42, 6.0), (0.76, 9.0)]) {
      canvas.drawRect(
        Rect.fromLTWH(0, size.height * y, size.width, thick),
        Paint()
          ..color = AppArtColors.roadRut.withValues(alpha: 0.35)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
      );
    }

    final shift = -(t * 2 % 1) * _repeat;
    final pebble = Paint();
    final blade = Paint()
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    for (var x0 = shift; x0 < size.width + _repeat; x0 += _repeat) {
      for (var i = 0; i < 16; i++) {
        final x = x0 + (i * 53.0) % _repeat;
        final y = 10 + (i * 37.0) % (size.height - 14);
        final r = 0.8 + (i % 4) * 0.5;
        pebble.color = (i.isEven ? AppArtColors.dust : AppArtColors.roadRut)
            .withValues(alpha: 0.7);
        canvas.drawOval(Rect.fromLTWH(x, y, r * 3, r * 1.6), pebble);
      }
      for (var i = 0; i < 60; i++) {
        final x = x0 + i * 3.0;
        final tall = 4 + 5 * (math.sin(i * 12.9898) * 0.5 + 0.5);
        blade.color = i % 3 == 0
            ? AppArtColors.fieldShade
            : AppArtColors.fieldSun;
        canvas.drawLine(
          Offset(x, 3),
          Offset(x + 2.5 * math.sin(i * 4.1), 3 - tall),
          blade,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_RoadPainter old) => old.t != t;
}
