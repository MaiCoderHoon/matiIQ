import 'package:flutter/material.dart';

import 'motion.dart';

/// A number that rolls up to [value] when it first appears or changes.
class CountUp extends StatelessWidget {
  const CountUp({
    super.key,
    required this.value,
    required this.format,
    required this.style,
  });

  final num value;
  final String Function(num value) format;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    if (Motion.reduced(context)) return Text(format(value), style: style);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: value * 0.6, end: value.toDouble()),
      duration: const Duration(milliseconds: 900),
      curve: Motion.emphasized,
      builder: (context, shown, _) => Text(format(shown), style: style),
    );
  }
}
