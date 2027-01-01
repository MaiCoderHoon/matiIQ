import 'package:flutter/material.dart';

import 'motion.dart';

/// Squashes its child while a finger is on it and springs back. It only
/// listens, so taps still reach the button inside.
class Pressable extends StatefulWidget {
  const Pressable({super.key, required this.child, this.pressed = 0.94});

  final Widget child;
  final double pressed;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  void _set(bool down) {
    if (_down != down && mounted) setState(() => _down = down);
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => _set(true),
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
      child: AnimatedScale(
        scale: _down && !Motion.reduced(context) ? widget.pressed : 1,
        duration: _down ? Motion.quick : Motion.medium,
        curve: _down ? Curves.easeOut : Motion.overshoot,
        child: widget.child,
      ),
    );
  }
}
