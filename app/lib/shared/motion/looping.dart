import 'package:flutter/material.dart';

import 'motion.dart';

/// Builds from a clock that runs 0 to 1 again and again. When loops are off it
/// stays at [rest].
class Looping extends StatefulWidget {
  const Looping({
    super.key,
    required this.builder,
    this.period = const Duration(seconds: 6),
    this.rest = 0,
    this.child,
  });

  final Duration period;
  final double rest;
  final Widget? child;
  final Widget Function(BuildContext context, double t, Widget? child) builder;

  @override
  State<Looping> createState() => _LoopingState();
}

class _LoopingState extends State<Looping> with SingleTickerProviderStateMixin {
  late final AnimationController _clock = AnimationController(
    vsync: this,
    duration: widget.period,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (Motion.loops(context)) {
      if (!_clock.isAnimating) _clock.repeat();
    } else {
      _clock
        ..stop()
        ..value = widget.rest;
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: AnimatedBuilder(
      animation: _clock,
      child: widget.child,
      builder: (context, child) => widget.builder(context, _clock.value, child),
    ),
  );
}
