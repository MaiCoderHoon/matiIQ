import 'package:flutter/material.dart';

/// How the app moves.
///
/// Everything here holds still when the phone asks for reduced motion.
/// [ambient] switches the endless loops (sky, paddy, halos) off on its own, so
/// widget tests can settle.
abstract final class Motion {
  static bool ambient = true;

  static const Duration quick = Duration(milliseconds: 180);
  static const Duration medium = Duration(milliseconds: 350);
  static const Duration entrance = Duration(milliseconds: 600);
  static const Duration stagger = Duration(milliseconds: 70);

  static const Curve emphasized = Curves.easeOutCubic;
  static const Curve overshoot = Curves.easeOutBack;

  static bool reduced(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context);

  static bool loops(BuildContext context) => ambient && !reduced(context);
}
