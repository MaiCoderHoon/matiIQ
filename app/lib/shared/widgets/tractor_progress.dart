import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';
import '../motion/motion.dart';
import 'living_art.dart';

/// A progress bar drawn as a road, with a loaded tractor that drives up to
/// [value].
class TractorProgress extends StatelessWidget {
  const TractorProgress({super.key, required this.value, required this.color});

  /// From 0 to 1.
  final double value;
  final Color color;

  static const double _tractor = 72;
  static const double _bar = 10;

  @override
  Widget build(BuildContext context) => Semantics(
    value: '${(value * 100).round()}%',
    child: TweenAnimationBuilder<double>(
      tween: Tween(begin: Motion.reduced(context) ? value : 0, end: value),
      duration: const Duration(milliseconds: 1600),
      curve: Curves.easeInOutCubic,
      child: const ArtImage(Art.tractor, width: _tractor),
      builder: (context, shown, tractor) => SizedBox(
        height: _tractor * Art.tractor.ratio + _bar - 2,
        child: Stack(
          children: [
            Align(
              alignment: Alignment.bottomCenter,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(_bar / 2),
                child: Container(
                  height: _bar,
                  color: AppColors.line,
                  alignment: AlignmentDirectional.centerStart,
                  child: FractionallySizedBox(
                    widthFactor: shown,
                    child: ColoredBox(
                      color: color,
                      child: const SizedBox.expand(),
                    ),
                  ),
                ),
              ),
            ),
            Align(
              alignment: Alignment(shown * 2 - 1, -1),
              child: Transform.translate(
                // Shakes only on the way.
                offset: Offset(0, math.sin(shown * 90).abs() * -1.2),
                child: tractor,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
