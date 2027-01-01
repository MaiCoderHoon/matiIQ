import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import 'motion.dart';

/// Fades and lifts its child in once, [order] steps after the screen opens.
/// The delay is part of the animation, so there is no timer to leak.
class Entrance extends StatefulWidget {
  const Entrance({
    super.key,
    required this.child,
    this.order = 0,
    this.offset = const Offset(0, 28),
    this.scaleFrom = 0.96,
    this.curve = Motion.emphasized,
  }) : _onOpen = false;

  /// Moves only while the screen is opening. A list builds its rows again as
  /// they scroll back in, and those should simply be there.
  const Entrance.onOpen({
    super.key,
    required this.child,
    this.order = 0,
    this.offset = const Offset(0, 28),
    this.scaleFrom = 0.96,
    this.curve = Motion.emphasized,
  }) : _onOpen = true;

  final Widget child;
  final int order;
  final Offset offset;
  final double scaleFrom;
  final Curve curve;
  final bool _onOpen;

  @override
  State<Entrance> createState() => _EntranceState();
}

class _EntranceState extends State<Entrance>
    with SingleTickerProviderStateMixin {
  /// When each open screen built its first row.
  static final _opened = Expando<Duration>();
  static const _openFor = Duration(milliseconds: 800);

  late final AnimationController _clock;
  late final Animation<double> _t;

  @override
  void initState() {
    super.initState();
    final delay = Motion.stagger * widget.order;
    final total = delay + Motion.entrance;
    _clock = AnimationController(vsync: this, duration: total);
    _t = CurvedAnimation(
      parent: _clock,
      curve: Interval(
        delay.inMicroseconds / total.inMicroseconds,
        1,
        curve: widget.curve,
      ),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_clock.isAnimating || _clock.isCompleted) return;
    if (Motion.reduced(context) || (widget._onOpen && _late())) {
      _clock.value = 1;
    } else {
      _clock.forward();
    }
  }

  bool _late() {
    final route = ModalRoute.of(context);
    if (route == null) return false;
    final now = SchedulerBinding.instance.currentSystemFrameTimeStamp;
    final opened = _opened[route] ??= now;
    return now - opened > _openFor;
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _t,
      child: widget.child,
      builder: (context, child) {
        final t = _t.value;
        final rest = 1 - t;
        final scale = widget.scaleFrom + (1 - widget.scaleFrom) * t;
        return Opacity(
          opacity: t.clamp(0, 1),
          alwaysIncludeSemantics: true,
          child: Transform.translate(
            offset: widget.offset * rest,
            child: Transform.scale(scale: scale, child: child),
          ),
        );
      },
    );
  }
}
