import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';
import '../../shared/motion/looping.dart';

/// The moving picture on one welcome page.
enum WelcomeScene { speak, sell, pool }

/// Draws [scene] on a 360 x 320 stage scaled to its box. [delta] is how far
/// the page is from the centre (-1 to 1): near and far layers slide at
/// different speeds, and the page's own parts grow in as it reaches 0.
class WelcomeSceneView extends StatelessWidget {
  const WelcomeSceneView({super.key, required this.scene, required this.delta});

  final WelcomeScene scene;
  final double delta;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Looping(
      period: const Duration(seconds: 8),
      rest: 0.15,
      builder: (context, t, _) => CustomPaint(
        size: Size.infinite,
        painter: switch (scene) {
          WelcomeScene.speak => _SpeakPainter(t, delta),
          WelcomeScene.sell => _SellPainter(t, delta),
          WelcomeScene.pool => _PoolPainter(t, delta),
        },
      ),
    ),
  );
}

Paint _fill(Color c) => Paint()..color = c;

Paint _line(Color c, double w) => Paint()
  ..color = c
  ..style = PaintingStyle.stroke
  ..strokeWidth = w
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

abstract class _ScenePainter extends CustomPainter {
  _ScenePainter(this.t, this.delta);

  final double t;
  final double delta;

  static const stage = Size(360, 320);

  /// 0 while the page is a full swipe away, 1 when it is centred.
  double get shown => (1 - delta.abs() * 1.4).clamp(0.0, 1.0);

  /// A wave that fits [times] whole turns in one loop, so it never jumps.
  double wave(int times, [double phase = 0]) =>
      math.sin((t * times + phase) * math.pi * 2);

  @override
  void paint(Canvas canvas, Size size) {
    _clouds(canvas, size);
    final scale = math.min(
      size.width / stage.width,
      size.height / stage.height,
    );
    canvas.translate(
      (size.width - stage.width * scale) / 2,
      size.height - stage.height * scale,
    );
    canvas.scale(scale);
    draw(canvas);
  }

  void draw(Canvas canvas);

  /// Clouds over the whole box, above the stage on a tall phone.
  void _clouds(Canvas canvas, Size size) {
    final paint = _fill(AppSkyColors.cloud.withValues(alpha: 0.75));
    for (final (x, y, s) in const [
      (0.16, 0.14, 1.0),
      (0.72, 0.07, 1.25),
      (0.50, 0.24, 0.7),
    ]) {
      canvas.save();
      canvas.translate(
        size.width * x + 16 * wave(1, x) - delta * 60 * s,
        size.height * y,
      );
      canvas.scale(s);
      // One path, so the overlaps do not show through.
      canvas.drawPath(
        Path()
          ..addOval(const Rect.fromLTWH(0, -6, 26, 26))
          ..addOval(const Rect.fromLTWH(14, -18, 36, 36))
          ..addOval(const Rect.fromLTWH(42, -6, 26, 26))
          ..addRRect(
            RRect.fromRectAndRadius(
              const Rect.fromLTWH(4, 4, 60, 16),
              const Radius.circular(8),
            ),
          ),
        paint,
      );
      canvas.restore();
    }
  }

  /// Draws [body] moved sideways by the swipe. A bigger [depth] is nearer.
  void layer(Canvas canvas, double depth, VoidCallback body) {
    canvas.save();
    canvas.translate(-delta * 120 * depth, 0);
    body();
    canvas.restore();
  }

  void at(Canvas canvas, Offset o, double scale, VoidCallback body) {
    if (scale <= 0) return;
    canvas.save();
    canvas.translate(o.dx, o.dy);
    canvas.scale(scale);
    body();
    canvas.restore();
  }

  void ground(Canvas canvas) {
    // Wider than the stage, so a wide phone and a swipe never show its end.
    layer(canvas, 0.3, () {
      canvas.drawPath(
        Path()
          ..moveTo(-400, 262)
          ..cubicTo(-200, 232, -60, 270, 80, 244)
          ..cubicTo(200, 222, 300, 262, 760, 236)
          ..lineTo(760, 330)
          ..lineTo(-400, 330)
          ..close(),
        _fill(AppArtColors.fieldFar),
      );
    });
    layer(canvas, 0.6, () {
      canvas.drawPath(
        Path()
          ..moveTo(-400, 286)
          ..cubicTo(-100, 264, 60, 292, 180, 276)
          ..cubicTo(300, 262, 420, 288, 760, 270)
          ..lineTo(760, 330)
          ..lineTo(-400, 330)
          ..close(),
        _fill(AppArtColors.fieldNear),
      );
    });
  }

  void sapling(Canvas canvas, Offset o, double scale, double phase) {
    at(canvas, o, scale, () {
      canvas.rotate(0.08 * wave(3, phase));
      canvas.drawLine(
        Offset.zero,
        const Offset(0, -26),
        _line(AppArtColors.bladeDark, 3),
      );
      for (final side in const [-1.0, 1.0]) {
        canvas.drawPath(
          Path()
            ..moveTo(0, -12)
            ..quadraticBezierTo(14 * side, -16, 18 * side, -32)
            ..quadraticBezierTo(2 * side, -28, 0, -12)
            ..close(),
          _fill(side < 0 ? AppArtColors.blade : AppArtColors.bladeLight),
        );
      }
    });
  }

  void coin(Canvas canvas, Offset o, double r, double turn) {
    canvas.save();
    canvas.translate(o.dx, o.dy);
    // Squeezing the width makes a flat coin look like it spins.
    final squeeze = math.max(0.15, math.cos(turn).abs());
    canvas.scale(squeeze, 1);
    canvas.drawCircle(Offset.zero, r, _fill(AppArtColors.grainEdge));
    canvas.drawCircle(Offset.zero, r * 0.82, _fill(AppSkyColors.sun));
    rupee(canvas, r * 0.5, AppArtColors.grainEdge);
    canvas.restore();
  }

  /// A rupee sign drawn as strokes, so it looks the same in every font.
  void rupee(Canvas canvas, double h, Color color) {
    final p = _line(color, h * 0.26);
    canvas.drawLine(Offset(-h * 0.6, -h), Offset(h * 0.6, -h), p);
    canvas.drawLine(Offset(-h * 0.6, -h * 0.4), Offset(h * 0.6, -h * 0.4), p);
    canvas.drawPath(
      Path()
        ..moveTo(-h * 0.6, -h)
        ..cubicTo(h * 0.5, -h, h * 0.5, h * 0.2, -h * 0.5, h * 0.2)
        ..lineTo(h * 0.35, h),
      p,
    );
  }

  @override
  bool shouldRepaint(covariant _ScenePainter old) =>
      old.t != t || old.delta != delta;
}

/// A farmer talks: rings of sound spread out and questions float up.
class _SpeakPainter extends _ScenePainter {
  _SpeakPainter(super.t, super.delta);

  @override
  void draw(Canvas canvas) {
    ground(canvas);
    final pop = Curves.easeOutBack.transform(shown);
    const mouth = Offset(180, 158);

    layer(canvas, 0.4, () {
      for (var i = 0; i < 4; i++) {
        final p = (t * 2 + i / 4) % 1;
        canvas.drawCircle(
          mouth,
          62 + 110 * p * shown,
          _line(
            AppColors.primary.withValues(alpha: 0.38 * (1 - p) * shown),
            5 - 3 * p,
          ),
        );
      }
    });

    layer(canvas, 0.8, () {
      for (final (x, s, phase) in const [
        (34.0, 1.1, 0.0),
        (70.0, 0.8, 0.3),
        (300.0, 0.9, 0.6),
        (334.0, 1.2, 0.1),
      ]) {
        sapling(canvas, Offset(x, 292), s, phase);
      }
    });

    layer(canvas, 1, () => _farmer(canvas, 3 * wave(4)));

    _bubble(canvas, const Offset(66, 92), 0, pop, AppColors.surface, () {
      rupee(canvas, 13, AppColors.primary);
    });
    _bubble(canvas, const Offset(298, 72), 0.35, pop, AppColors.surface, () {
      _leaf(canvas);
    });
    _bubble(canvas, const Offset(312, 176), 0.7, pop, AppColors.surface, () {
      _rain(canvas);
    });
  }

  void _farmer(Canvas canvas, double bob) {
    // Shoulders and scarf.
    canvas.drawPath(
      Path()
        ..moveTo(98, 330)
        ..cubicTo(98, 250, 130, 226, 180, 226)
        ..cubicTo(230, 226, 262, 250, 262, 330)
        ..close(),
      _fill(AppArtColors.wall),
    );
    canvas.drawPath(
      Path()
        ..moveTo(138, 232)
        ..cubicTo(160, 262, 200, 262, 222, 232)
        ..lineTo(234, 244)
        ..cubicTo(206, 284, 154, 284, 126, 244)
        ..close(),
      _fill(AppColors.accent),
    );
    canvas.save();
    canvas.translate(0, bob);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(162, 196, 36, 46),
        const Radius.circular(16),
      ),
      _fill(AppArtColors.skinShade),
    );
    for (final x in const [131.0, 229.0]) {
      canvas.drawCircle(Offset(x, 158), 10, _fill(AppArtColors.skinShade));
    }
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(180, 156), width: 98, height: 108),
      _fill(AppArtColors.skin),
    );
    // Eyes: a short blink twice a loop.
    final blink = (t * 2) % 1 > 0.95 ? 0.15 : 1.0;
    for (final x in const [160.0, 200.0]) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, 150), width: 9, height: 11 * blink),
        _fill(AppColors.ink),
      );
      canvas.drawLine(
        Offset(x - 9, 137),
        Offset(x + 9, 137),
        _line(AppColors.ink, 4),
      );
    }
    // The mouth opens and closes as if talking.
    final open = 4 + 8 * (0.5 + 0.5 * wave(14)) * (0.6 + 0.4 * wave(3));
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(180, 189), width: 24, height: open),
      _fill(AppArtColors.mouth),
    );
    canvas.drawPath(
      Path()
        ..moveTo(180, 172)
        ..cubicTo(162, 164, 150, 174, 142, 184)
        ..cubicTo(158, 186, 172, 184, 180, 180)
        ..cubicTo(188, 184, 202, 186, 218, 184)
        ..cubicTo(210, 174, 198, 164, 180, 172)
        ..close(),
      _fill(AppColors.ink),
    );
    // Turban: three wraps and a tail that flutters.
    canvas.drawPath(
      Path()
        ..moveTo(222, 112)
        ..quadraticBezierTo(250, 116 + 5 * wave(5), 262, 150 + 8 * wave(5))
        ..quadraticBezierTo(244, 142, 224, 132)
        ..close(),
      _fill(AppArtColors.turbanShade),
    );
    canvas.drawPath(
      Path()
        ..moveTo(124, 134)
        ..cubicTo(112, 78, 146, 62, 182, 62)
        ..cubicTo(220, 62, 250, 80, 236, 134)
        ..cubicTo(214, 116, 146, 116, 124, 134)
        ..close(),
      _fill(AppArtColors.turban),
    );
    for (final y in const [0.0, 17.0, 33.0]) {
      canvas.drawPath(
        Path()
          ..moveTo(128 + y * 0.3, 118 - y)
          ..quadraticBezierTo(184, 92 - y, 234 - y * 0.3, 114 - y * 0.9),
        _line(AppArtColors.turbanShade, 4),
      );
    }
    canvas.restore();
  }

  void _bubble(
    Canvas canvas,
    Offset o,
    double phase,
    double pop,
    Color color,
    VoidCallback icon,
  ) {
    final lift = Offset(4 * wave(2, phase), 9 * wave(3, phase));
    layer(canvas, 1.6 + phase, () {
      at(canvas, o + lift, pop, () {
        canvas.drawCircle(
          const Offset(0, 5),
          31,
          _fill(AppColors.primaryDark.withValues(alpha: 0.12)),
        );
        final tail = o.dx < 180 ? 1.0 : -1.0;
        canvas.drawPath(
          Path()
            ..moveTo(6 * tail, 24)
            ..lineTo(32 * tail, 36)
            ..lineTo(24 * tail, 12)
            ..close(),
          _fill(color),
        );
        canvas.drawCircle(Offset.zero, 30, _fill(color));
        icon();
      });
    });
  }

  void _leaf(Canvas canvas) {
    canvas.drawPath(
      Path()
        ..moveTo(-13, 13)
        ..cubicTo(-18, -12, 4, -18, 16, -16)
        ..cubicTo(18, 4, 8, 18, -13, 13)
        ..close(),
      _fill(AppArtColors.bladeMid),
    );
    canvas.drawLine(
      const Offset(-16, 17),
      const Offset(8, -8),
      _line(AppColors.primaryDark, 2.5),
    );
  }

  void _rain(Canvas canvas) {
    final cloud = _fill(AppArtColors.window);
    canvas.drawCircle(const Offset(-8, -4), 8, cloud);
    canvas.drawCircle(const Offset(3, -9), 10, cloud);
    canvas.drawCircle(const Offset(12, -3), 7, cloud);
    canvas.drawRect(const Rect.fromLTWH(-9, -5, 22, 9), cloud);
    for (var i = 0; i < 3; i++) {
      final fall = (t * 8 + i / 3) % 1;
      final x = -7.0 + i * 8;
      canvas.drawLine(
        Offset(x, 8 + 8 * fall),
        Offset(x - 2, 12 + 8 * fall),
        _line(AppColors.primary.withValues(alpha: 1 - fall), 2.5),
      );
    }
  }
}

/// Three mandis race up; the best one wins the coins.
class _SellPainter extends _ScenePainter {
  _SellPainter(super.t, super.delta);

  @override
  void draw(Canvas canvas) {
    ground(canvas);
    layer(canvas, 0.7, () {
      _mandi(canvas, 74, 84, AppArtColors.hillNear, AppArtColors.bladeMid, 0);
      _mandi(canvas, 286, 116, AppArtColors.grain, AppArtColors.roof, 0.2);
    });
    layer(canvas, 1, () {
      _rays(canvas);
      _mandi(canvas, 180, 168, AppColors.primary, AppColors.accent, 0.1);
      _crown(canvas);
    });
    layer(canvas, 1.5, () {
      for (var i = 0; i < 9; i++) {
        final p = (t * 2 + i * 0.37) % 1;
        final x = 36 + (i * 83) % 290;
        canvas.save();
        canvas.translate(0, -30 * (1 - shown));
        _fade(canvas, math.sin(p * math.pi) * shown, () {
          coin(
            canvas,
            Offset(x + 8 * wave(2, i / 9), 20 + 240 * p * p),
            10 + (i % 3) * 2,
            t * math.pi * 12 + i,
          );
        });
        canvas.restore();
      }
    });
  }

  void _fade(Canvas canvas, double alpha, VoidCallback body) {
    if (alpha <= 0.02) return;
    canvas.saveLayer(
      const Rect.fromLTWH(-200, -100, 760, 520),
      Paint()..color = Color.fromRGBO(0, 0, 0, alpha.clamp(0, 1)),
    );
    body();
    canvas.restore();
  }

  double _grow(double lag) =>
      Curves.easeOutBack.transform(((shown - lag) / (1 - lag)).clamp(0.0, 1.0));

  void _rays(Canvas canvas) {
    at(canvas, const Offset(180, 92), shown, () {
      canvas.rotate(t * math.pi / 2);
      for (var i = 0; i < 12; i++) {
        canvas.rotate(math.pi / 6);
        canvas.drawPath(
          Path()
            ..moveTo(0, 0)
            ..lineTo(-13, -150)
            ..lineTo(13, -150)
            ..close(),
          _fill(AppSkyColors.sun.withValues(alpha: 0.28)),
        );
      }
    });
  }

  /// A bar with a market stall on top of it.
  void _mandi(
    Canvas canvas,
    double x,
    double height,
    Color bar,
    Color awning,
    double lag,
  ) {
    final h = height * _grow(lag) + 3 * wave(2, lag);
    final top = 290 - h;
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTRB(x - 36, top, x + 36, 300),
        topLeft: const Radius.circular(10),
        topRight: const Radius.circular(10),
      ),
      _fill(bar),
    );
    at(canvas, Offset(x, top), math.min(1, shown + 0.01), () {
      canvas.drawRect(
        const Rect.fromLTWH(-26, -26, 52, 26),
        _fill(AppArtColors.wall),
      );
      canvas.drawRect(
        const Rect.fromLTWH(-30, -14, 60, 14),
        _fill(AppArtColors.trunk),
      );
      for (var i = 0; i < 4; i++) {
        canvas.drawCircle(
          Offset(-20 + i * 13.0, -16),
          6,
          _fill(i.isEven ? AppArtColors.grain : AppArtColors.tree),
        );
      }
      for (var i = 0; i < 6; i++) {
        canvas.drawRRect(
          RRect.fromRectAndCorners(
            Rect.fromLTWH(-36 + i * 12.0, -44, 12, 20),
            bottomLeft: const Radius.circular(6),
            bottomRight: const Radius.circular(6),
          ),
          _fill(i.isEven ? awning : AppColors.surface),
        );
      }
    });
  }

  void _crown(Canvas canvas) {
    final h = 168 * _grow(0.1) + 3 * wave(2, 0.1);
    final hop = (wave(6)).abs() * 14;
    at(canvas, Offset(180, 290 - h - 74 - hop), _grow(0.3), () {
      coin(canvas, Offset.zero, 24, t * math.pi * 4);
    });
  }
}

/// A tractor pulls the whole village's sacks to market.
class _PoolPainter extends _ScenePainter {
  _PoolPainter(super.t, super.delta);

  @override
  void draw(Canvas canvas) {
    ground(canvas);
    layer(canvas, 0.5, () {
      _house(canvas, const Offset(48, 250), 1, AppArtColors.roof, 0.0);
      _house(canvas, const Offset(168, 240), 0.85, AppColors.accent, 0.15);
      _house(canvas, const Offset(300, 248), 1.05, AppColors.soil, 0.3);
      // Bunting between the houses: the village works together.
      for (final (from, to) in const [
        (Offset(48, 176), Offset(168, 178)),
        (Offset(168, 178), Offset(300, 170)),
      ]) {
        _bunting(canvas, from, to);
      }
    });

    // The road scrolls under a tractor that stays in view.
    canvas.drawRect(
      const Rect.fromLTWH(-400, 288, 1160, 42),
      _fill(AppColors.soil),
    );
    for (var i = -6; i < 14; i++) {
      final x = i * 60 - (t * 16 % 1) * 60;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, 308, 30, 4),
          const Radius.circular(2),
        ),
        _fill(AppSkyColors.dawnLow),
      );
    }

    canvas.save();
    // Drives in from the left as the page arrives.
    canvas.translate(-(1 - shown) * 320, 1.5 * wave(18));
    _trolley(canvas);
    _tractor(canvas);
    canvas.restore();
  }

  void _house(Canvas canvas, Offset o, double s, Color roof, double lag) {
    final grow = Curves.easeOutBack.transform(
      ((shown - lag) / (1 - lag)).clamp(0.0, 1.0),
    );
    at(canvas, o, s * grow, () {
      canvas.drawRect(
        const Rect.fromLTWH(-34, -46, 68, 60),
        _fill(AppArtColors.wall),
      );
      canvas.drawPath(
        Path()
          ..moveTo(-44, -44)
          ..lineTo(0, -78)
          ..lineTo(44, -44)
          ..close(),
        _fill(roof),
      );
      canvas.drawRect(
        const Rect.fromLTWH(-9, -22, 18, 36),
        _fill(AppArtColors.door),
      );
      for (final x in const [-26.0, 15.0]) {
        canvas.drawRect(
          Rect.fromLTWH(x, -32, 11, 12),
          _fill(AppArtColors.window),
        );
      }
      for (var i = 0; i < 3; i++) {
        final p = (t * 2 + i / 3 + lag) % 1;
        canvas.drawCircle(
          Offset(24 + 8 * p + 3 * wave(3, i / 3), -74 - 34 * p),
          3 + 6 * p,
          _fill(AppSkyColors.cloud.withValues(alpha: 0.7 * (1 - p))),
        );
      }
    });
  }

  void _bunting(Canvas canvas, Offset a, Offset b) {
    final sag = 16 + 3 * wave(3, a.dx);
    Offset on(double p) =>
        Offset.lerp(a, b, p)! + Offset(0, 4 * sag * p * (1 - p));
    final shownLine = shown;
    final path = Path()..moveTo(a.dx, a.dy);
    for (var i = 1; i <= 20; i++) {
      final p = on(i / 20 * shownLine);
      path.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(path, _line(AppArtColors.trunk, 1.5));
    const colors = [
      AppColors.accent,
      AppColors.primary,
      AppColors.alert,
      AppArtColors.window,
    ];
    for (var i = 1; i < 8; i++) {
      if (i / 8 > shownLine) break;
      final p = on(i / 8);
      canvas.drawPath(
        Path()
          ..moveTo(p.dx - 5, p.dy)
          ..lineTo(p.dx + 5, p.dy)
          ..lineTo(p.dx + 2 * wave(4, i / 8), p.dy + 11)
          ..close(),
        _fill(colors[i % colors.length]),
      );
    }
  }

  void _trolley(Canvas canvas) {
    for (final (i, o) in const [
      Offset(64, 248),
      Offset(92, 248),
      Offset(120, 248),
      Offset(78, 226),
      Offset(106, 226),
      Offset(92, 205),
    ].indexed) {
      // Sacks land one after another once the trolley is in.
      final p = ((shown - 0.35 - i * 0.07) / 0.28).clamp(0.0, 1.0);
      final drop = 1 - Curves.bounceOut.transform(p);
      if (p > 0) _sack(canvas, o - Offset(0, 90 * drop), i);
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(40, 256, 106, 24),
        const Radius.circular(4),
      ),
      _fill(AppColors.primaryDark),
    );
    canvas.drawLine(
      const Offset(146, 276),
      const Offset(184, 276),
      _line(AppColors.ink, 4),
    );
    _wheel(canvas, const Offset(68, 288), 14);
    _wheel(canvas, const Offset(118, 288), 14);
  }

  void _sack(Canvas canvas, Offset o, int i) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: o, width: 27, height: 23),
        const Radius.circular(9),
      ),
      _fill(i.isEven ? AppArtColors.grain : AppArtColors.stalk),
    );
    canvas.drawLine(
      o + const Offset(-7, -5),
      o + const Offset(7, -5),
      _line(AppArtColors.grainEdge, 2),
    );
  }

  void _tractor(Canvas canvas) {
    // Exhaust puffs trail behind the pipe.
    for (var i = 0; i < 4; i++) {
      final p = (t * 6 + i / 4) % 1;
      canvas.drawCircle(
        Offset(277 - 42 * p, 196 - 26 * p),
        3 + 9 * p,
        _fill(AppColors.inkSecondary.withValues(alpha: 0.28 * (1 - p))),
      );
    }
    canvas.drawLine(
      const Offset(277, 236),
      const Offset(277, 204),
      _line(AppColors.ink, 5),
    );
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        const Rect.fromLTWH(232, 232, 78, 40),
        topRight: const Radius.circular(14),
        bottomRight: const Radius.circular(8),
      ),
      _fill(AppColors.alert),
    );
    // Cab, with the farmer inside.
    canvas.drawRect(
      const Rect.fromLTWH(188, 196, 50, 56),
      _fill(AppSkyColors.noonTop),
    );
    canvas.drawCircle(const Offset(214, 224), 11, _fill(AppArtColors.skin));
    canvas.drawArc(
      const Rect.fromLTWH(201, 209, 26, 24),
      math.pi,
      math.pi,
      true,
      _fill(AppArtColors.turban),
    );
    canvas.drawRect(
      const Rect.fromLTWH(188, 240, 52, 32),
      _fill(AppColors.alert),
    );
    canvas.drawRect(
      const Rect.fromLTWH(188, 196, 50, 56),
      _line(AppColors.ink, 3),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(180, 188, 66, 9),
        const Radius.circular(4),
      ),
      _fill(AppColors.accent),
    );
    canvas.drawCircle(const Offset(308, 246), 5, _fill(AppSkyColors.sun));
    _wheel(canvas, const Offset(210, 276), 27);
    _wheel(canvas, const Offset(292, 286), 16);
  }

  void _wheel(Canvas canvas, Offset o, double r) {
    canvas.save();
    canvas.translate(o.dx, o.dy);
    canvas.rotate(t * math.pi * 2 * (r > 20 ? 6 : 10));
    canvas.drawCircle(Offset.zero, r, _fill(AppColors.ink));
    for (var i = 0; i < 8; i++) {
      canvas.rotate(math.pi / 4);
      canvas.drawLine(
        Offset(0, r - 1),
        Offset(0, r + 2),
        _line(AppColors.ink, r * 0.3),
      );
    }
    canvas.drawCircle(Offset.zero, r * 0.55, _fill(AppColors.accent));
    for (var i = 0; i < 5; i++) {
      canvas.rotate(math.pi * 2 / 5);
      canvas.drawCircle(Offset(0, r * 0.34), r * 0.08, _fill(AppColors.ink));
    }
    canvas.restore();
  }
}
