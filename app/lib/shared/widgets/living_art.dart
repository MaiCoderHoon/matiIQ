import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../motion/looping.dart';

/// The cut-out pictures in `assets/art/`, with their height over width.
enum Art {
  farmer('farmer', 875 / 900),
  sun('sun', 247 / 253),
  cloudWide('cloud_wide', 127 / 430),
  cloudTall('cloud_tall', 161 / 340),
  cloudSmall('cloud_small', 74 / 281),
  paddy('paddy', 284 / 334),
  paddyLeft('paddy_left', 332 / 351),
  houseA('house_a', 362 / 603),
  houseB('house_b', 376 / 579),
  houseC('house_c', 325 / 644),
  stallA('stall_a', 295 / 336),
  stallB('stall_b', 330 / 450),
  stallC('stall_c', 301 / 449),
  tractor('tractor', 272 / 470),
  coin('coin', 189 / 182),
  balloonRed('balloon_red', 245 / 201),
  balloonLime('balloon_lime', 245 / 191),
  balloonGold('balloon_gold', 245 / 190),
  balloonBlue('balloon_blue', 245 / 198),
  balloonGreen('balloon_green', 245 / 199),
  hills('hills', 122 / 1480);

  const Art(String name, this.ratio) : asset = 'assets/art/$name.webp';

  final String asset;
  final double ratio;

  AssetImage get image => AssetImage(asset);
}

/// A still picture, [width] wide.
class ArtImage extends StatelessWidget {
  const ArtImage(this.art, {super.key, required this.width, this.opacity = 1});

  final Art art;
  final double width;
  final double opacity;

  @override
  Widget build(BuildContext context) => Image(
    image: art.image,
    width: width,
    height: width * art.ratio,
    fit: BoxFit.fill,
    opacity: opacity == 1 ? null : AlwaysStoppedAnimation(opacity),
    filterQuality: FilterQuality.medium,
    excludeFromSemantics: true,
    gaplessPlayback: true,
  );
}

/// How far the point ([x], [y]) of a picture has moved at time [t]. All are
/// fractions: of the picture for the point and the answer, of the loop for [t].
typedef Warp = Offset Function(double x, double y, double t);

/// The ways the pictures bend.
abstract final class Warps {
  static double _wave(double t, [double phase = 0]) =>
      math.sin((t + phase) * math.pi * 2);

  static double _smooth(double from, double to, double v) {
    final p = ((v - from) / (to - from)).clamp(0.0, 1.0);
    return p * p * (3 - 2 * p);
  }

  static double _bell(double v, double centre, double spread) {
    final d = (v - centre) / spread;
    return math.exp(-d * d);
  }

  /// Rooted at the bottom; the heads swing most and a little late.
  static Offset sway(double x, double y, double t) {
    final up = 1 - y;
    return Offset(0.055 * up * up * _wave(t, -0.12 * up), 0);
  }

  /// The tree on the right of each house moves; the house does not.
  static Offset tree(double x, double y, double t) {
    final crown = _smooth(0.45, 0.8, x) * (1 - _smooth(0.35, 0.7, y));
    return Offset(
      0.010 * crown * _wave(t),
      0.006 * crown * _wave(t * 2, x * 0.7),
    );
  }

  /// The farmer talks: the jaw drops and closes unevenly, the end of the
  /// turban flutters. The eyes, nose and moustache stay as they are.
  static Offset talk(double x, double y, double t) {
    final words = (0.55 + 0.45 * _wave(t * 2)) * (0.5 - 0.5 * _wave(t * 11));
    final jaw =
        _smooth(0.478, 0.51, y) *
        (1 - _smooth(0.60, 0.70, y)) *
        _bell(x, 0.485, 0.13);
    final tail =
        _smooth(0.44, 0.70, y) *
        (1 - _smooth(0.70, 0.78, y)) *
        _bell(x, 0.78, 0.10);
    return Offset(
      0.018 * tail * _wave(t * 3, y * 0.6),
      0.013 * jaw * words + 0.006 * tail * _wave(t * 2, x),
    );
  }
}

/// A picture that bends. It is drawn on a fine net of triangles and [warp]
/// moves the corners, so one still picture can sway or speak.
class LivingArt extends StatefulWidget {
  const LivingArt(
    this.art, {
    super.key,
    required this.width,
    required this.warp,
    this.period = const Duration(seconds: 4),
  });

  final Art art;
  final double width;
  final Warp warp;
  final Duration period;

  @override
  State<LivingArt> createState() => _LivingArtState();
}

class _LivingArtState extends State<LivingArt> {
  ImageStream? _stream;
  ImageInfo? _info;
  ui.ImageShader? _shader;
  late final _listener = ImageStreamListener(_show);

  void _show(ImageInfo info, bool _) {
    setState(() {
      _drop();
      _info = info;
      _shader = ui.ImageShader(
        info.image,
        TileMode.clamp,
        TileMode.clamp,
        Matrix4.identity().storage,
        filterQuality: FilterQuality.medium,
      );
    });
  }

  void _drop() {
    // The shader is left to the garbage collector: on the web its dispose also
    // frees the picture, which other screens still use.
    _info?.dispose();
    _shader = null;
    _info = null;
  }

  void _load() {
    final stream = widget.art.image.resolve(
      createLocalImageConfiguration(context),
    );
    if (stream.key == _stream?.key) return;
    _stream?.removeListener(_listener);
    _stream = stream..addListener(_listener);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _load();
  }

  @override
  void didUpdateWidget(LivingArt old) {
    super.didUpdateWidget(old);
    if (old.art != widget.art) _load();
  }

  @override
  void dispose() {
    _stream?.removeListener(_listener);
    _drop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = Size(widget.width, widget.width * widget.art.ratio);
    final image = _info?.image;
    final shader = _shader;
    if (image == null || shader == null) return SizedBox.fromSize(size: size);
    return Looping(
      period: widget.period,
      builder: (context, t, _) => CustomPaint(
        size: size,
        painter: _NetPainter(image, shader, widget.warp, t),
      ),
    );
  }
}

class _NetPainter extends CustomPainter {
  _NetPainter(this.image, this.shader, this.warp, this.t);

  final ui.Image image;
  final ui.ImageShader shader;
  final Warp warp;
  final double t;

  static const _cols = 20;
  static const _rows = 40;

  static final Uint16List _triangles = () {
    final list = Uint16List(_cols * _rows * 6);
    var i = 0;
    for (var r = 0; r < _rows; r++) {
      for (var c = 0; c < _cols; c++) {
        final a = r * (_cols + 1) + c;
        final below = a + _cols + 1;
        for (final corner in [a, a + 1, below, a + 1, below + 1, below]) {
          list[i++] = corner;
        }
      }
    }
    return list;
  }();

  @override
  void paint(Canvas canvas, Size size) {
    const count = (_cols + 1) * (_rows + 1);
    final at = Float32List(count * 2);
    final from = Float32List(count * 2);
    var i = 0;
    for (var r = 0; r <= _rows; r++) {
      final y = r / _rows;
      for (var c = 0; c <= _cols; c++) {
        final x = c / _cols;
        final moved = warp(x, y, t);
        at[i] = (x + moved.dx) * size.width;
        from[i++] = x * image.width;
        at[i] = (y + moved.dy) * size.height;
        from[i++] = y * image.height;
      }
    }
    final net = ui.Vertices.raw(
      VertexMode.triangles,
      at,
      textureCoordinates: from,
      indices: _triangles,
    );
    canvas.drawVertices(net, BlendMode.srcOver, Paint()..shader = shader);
    net.dispose();
  }

  @override
  bool shouldRepaint(_NetPainter old) =>
      old.t != t || old.image != image || old.warp != warp;
}
