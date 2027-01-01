import 'package:flutter/material.dart';

import 'motion.dart';

/// New screens rise, grow and fade in; the one underneath eases back.
class RisePageTransitionsBuilder extends PageTransitionsBuilder {
  const RisePageTransitionsBuilder();

  @override
  Duration get transitionDuration => const Duration(milliseconds: 420);

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (Motion.reduced(context)) return child;
    final enter = CurvedAnimation(
      parent: animation,
      curve: Motion.emphasized,
      reverseCurve: Curves.easeInCubic,
    );
    final behind = CurvedAnimation(
      parent: secondaryAnimation,
      curve: Motion.emphasized,
    );
    return ScaleTransition(
      scale: Tween<double>(begin: 1, end: 0.94).animate(behind),
      child: FadeTransition(
        opacity: enter,
        child: SlideTransition(
          position: Tween(
            begin: const Offset(0, 0.08),
            end: Offset.zero,
          ).animate(enter),
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.96, end: 1).animate(enter),
            child: child,
          ),
        ),
      ),
    );
  }
}
