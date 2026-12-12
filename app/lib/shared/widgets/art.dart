import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';

/// Decorative artwork drawn in code from [AppArtColors], so it needs no image
/// assets and no extra package. None of it carries meaning: every piece is
/// excluded from the semantics tree.

/// The brand leaf.
class BrandLeaf extends StatelessWidget {
  const BrandLeaf({super.key, this.size = 28});

  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(size: Size.square(size), painter: const _LeafPainter()),
  );
}

/// Paddy stalks with ripe grain, for the right edge of a title band.
class PaddyArt extends StatelessWidget {
  const PaddyArt({super.key, this.size = 112});

  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(size: Size.square(size), painter: const _PaddyPainter()),
  );
}

/// A small village house under a tree, for the Village Pool title band.
class VillageArt extends StatelessWidget {
  const VillageArt({super.key, this.width = 140});

  final double width;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size(width, width * 110 / 150),
      painter: const _VillagePainter(),
    ),
  );
}

/// Two soft hills along the bottom of a title band. Stretches to its box.
class HillsArt extends StatelessWidget {
  const HillsArt({super.key});

  @override
  Widget build(BuildContext context) => const ExcludeSemantics(
    child: CustomPaint(painter: _HillsPainter(), size: Size.infinite),
  );
}

Paint _fill(Color c) => Paint()..color = c;

Paint _stroke(Color c, double w) => Paint()
  ..color = c
  ..style = PaintingStyle.stroke
  ..strokeWidth = w
  ..strokeCap = StrokeCap.round;

class _LeafPainter extends CustomPainter {
  const _LeafPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 32);
    final leaf = Path()
      ..moveTo(4, 28)
      ..cubicTo(4, 14, 13, 5, 29, 3)
      ..cubicTo(29, 19, 20, 28, 4, 28)
      ..close();
    canvas.drawPath(leaf, _fill(AppColors.primary));
    final vein = Path()
      ..moveTo(4, 28)
      ..quadraticBezierTo(14, 17, 24, 9);
    canvas.drawPath(vein, _stroke(AppColors.sage, 2));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _PaddyPainter extends CustomPainter {
  const _PaddyPainter();

  static void _grain(
    Canvas c,
    double x,
    double y,
    double deg,
    double rx,
    double ry,
  ) {
    c.save();
    c.translate(x, y);
    c.rotate(deg * 3.1415926535 / 180);
    final r = Rect.fromCenter(
      center: Offset.zero,
      width: rx * 2,
      height: ry * 2,
    );
    c.drawOval(r, _fill(AppArtColors.grain));
    c.drawOval(r, _stroke(AppArtColors.grainEdge, 0.8));
    c.restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 120);
    canvas.drawPath(
      Path()
        ..moveTo(70, 118)
        ..cubicTo(66, 92, 60, 72, 44, 58),
      _stroke(AppArtColors.bladeMid, 3),
    );
    canvas.drawPath(
      Path()
        ..moveTo(78, 118)
        ..cubicTo(80, 90, 92, 70, 112, 56),
      _stroke(AppArtColors.bladeDark, 3),
    );
    canvas.drawPath(
      Path()
        ..moveTo(74, 118)
        ..cubicTo(74, 86, 76, 60, 86, 30),
      _stroke(AppArtColors.blade, 3),
    );
    canvas.drawPath(
      Path()
        ..moveTo(86, 30)
        ..cubicTo(80, 22, 70, 16, 56, 14),
      _stroke(AppArtColors.stalk, 2),
    );
    for (final g in const [
      [60.0, 13.0, -10.0],
      [66.0, 16.0, -25.0],
      [62.0, 19.0, 20.0],
      [72.0, 20.0, -35.0],
      [68.0, 24.0, 15.0],
      [78.0, 25.0, -45.0],
      [74.0, 29.0, 10.0],
      [82.0, 31.0, -60.0],
      [56.0, 17.0, 30.0],
    ]) {
      _grain(canvas, g[0], g[1], g[2], 4.6, 2.4);
    }
    canvas.drawPath(
      Path()
        ..moveTo(86, 32)
        ..cubicTo(94, 26, 102, 26, 110, 30),
      _stroke(AppArtColors.stalk, 2),
    );
    for (final g in const [
      [94.0, 27.0, -15.0],
      [100.0, 27.0, 5.0],
      [106.0, 29.0, 25.0],
      [97.0, 31.0, 35.0],
      [103.0, 33.0, 45.0],
    ]) {
      _grain(canvas, g[0], g[1], g[2], 4.4, 2.3);
    }
    void blade(Color c, List<double> p) {
      canvas.drawPath(
        Path()
          ..moveTo(p[0], p[1])
          ..cubicTo(p[2], p[3], p[4], p[5], p[6], p[7])
          ..cubicTo(p[8], p[9], p[10], p[11], p[12], p[13])
          ..close(),
        _fill(c),
      );
    }

    blade(AppArtColors.blade, [
      72,
      118,
      70,
      96,
      62,
      80,
      52,
      72,
      64,
      80,
      72,
      92,
      76,
      118,
    ]);
    blade(AppArtColors.bladeDark, [
      76,
      118,
      80,
      96,
      90,
      84,
      104,
      78,
      92,
      88,
      84,
      100,
      82,
      118,
    ]);
    blade(AppArtColors.bladeLight, [
      74,
      118,
      76,
      92,
      84,
      70,
      98,
      52,
      88,
      72,
      82,
      94,
      80,
      118,
    ]);
    blade(AppArtColors.bladeMid, [
      70,
      118,
      62,
      100,
      52,
      92,
      38,
      88,
      52,
      96,
      62,
      104,
      66,
      118,
    ]);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _HillsPainter extends CustomPainter {
  const _HillsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 360, size.height / 46);
    canvas.drawPath(
      Path()
        ..moveTo(0, 30)
        ..cubicTo(40, 14, 80, 20, 120, 26)
        ..cubicTo(160, 32, 200, 8, 250, 18)
        ..cubicTo(300, 28, 330, 30, 360, 16)
        ..lineTo(360, 46)
        ..lineTo(0, 46)
        ..close(),
      _fill(AppArtColors.hillFar),
    );
    canvas.drawPath(
      Path()
        ..moveTo(0, 38)
        ..cubicTo(50, 26, 100, 34, 160, 32)
        ..cubicTo(220, 30, 260, 22, 360, 34)
        ..lineTo(360, 46)
        ..lineTo(0, 46)
        ..close(),
      _fill(AppArtColors.hillNear),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _VillagePainter extends CustomPainter {
  const _VillagePainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 150);
    canvas.drawCircle(const Offset(96, 34), 22, _fill(AppArtColors.tree));
    canvas.drawCircle(const Offset(114, 40), 18, _fill(AppArtColors.treeDark));
    canvas.drawCircle(const Offset(84, 46), 16, _fill(AppArtColors.treeLight));
    canvas.drawRect(
      const Rect.fromLTWH(98, 52, 5, 30),
      _fill(AppArtColors.trunk),
    );
    canvas.drawPath(
      Path()
        ..moveTo(52, 66)
        ..lineTo(78, 48)
        ..lineTo(104, 66)
        ..close(),
      _fill(AppArtColors.roof),
    );
    canvas.drawRect(
      const Rect.fromLTWH(56, 66, 44, 26),
      _fill(AppArtColors.wall),
    );
    canvas.drawRect(
      const Rect.fromLTWH(70, 76, 10, 16),
      _fill(AppArtColors.door),
    );
    canvas.drawRect(
      const Rect.fromLTWH(86, 72, 8, 8),
      _fill(AppArtColors.window),
    );
    canvas.drawPath(
      Path()
        ..moveTo(0, 92)
        ..cubicTo(30, 80, 60, 86, 90, 84)
        ..cubicTo(120, 82, 135, 78, 150, 80)
        ..lineTo(150, 110)
        ..lineTo(0, 110)
        ..close(),
      _fill(AppArtColors.fieldFar),
    );
    canvas.drawPath(
      Path()
        ..moveTo(0, 100)
        ..cubicTo(40, 92, 90, 98, 150, 92)
        ..lineTo(150, 110)
        ..lineTo(0, 110)
        ..close(),
      _fill(AppArtColors.fieldNear),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
