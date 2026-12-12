import 'package:flutter/material.dart';

/// Design tokens for BhoomiIQ. Mirrors `DESIGN.md` at the repository root;
/// `test/theme/design_md_sync_test.dart` fails if the two drift apart.
/// Light theme only (eng review D3 A).

/// Colours.
///
/// The first group is printed on the UX board (`docs/design/ux-board.png`).
/// The second group is derived by us, not printed on the board: it exists so
/// text meets 4.5:1 contrast and so nothing is pure white or black.
abstract final class AppColors {
  // On the board.
  static const Color primary = Color(0xFF1B5E20);
  static const Color secondary = Color(0xFF2E7D32);
  static const Color accent = Color(0xFFF9A825);
  static const Color soil = Color(0xFF795548);
  static const Color alert = Color(0xFFD32F2F);
  static const Color surface = Color(0xFFFFF8E1);
  static const Color background = Color(0xFFF6F1E6);

  // Derived.
  static const Color onPrimary = Color(0xFFF3FAF2);
  static const Color ink = Color(0xFF16301A);
  static const Color inkSecondary = Color(0xFF4A5A4C);
  static const Color line = Color(0xFFDDD4BF);
  static const Color control = Color(0xFF7A8B7C);
  static const Color disabledSurface = Color(0xFFE4DDCB);
  static const Color disabledInk = Color(0xFF4F5D51);

  /// Green-tinted shadow: primary at 20% opacity. Shadows always carry a
  /// vertical offset plus soft blur, never a zero-offset halo.
  static const Color shadow = Color(0x331B5E20);
}

/// 4 / 8 / 16 / 24 spacing scale.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
}

/// Corner radius by role.
abstract final class AppRadius {
  /// Small elements.
  static const double sm = 8;

  /// Inputs and buttons.
  static const double input = 12;

  /// Cards and chat bubbles.
  static const double card = 16;

  /// Chips, pills and the language chip.
  static const double pill = 24;
}

/// Elevation scale. The verdict card uses [medium], other cards [low].
abstract final class AppElevation {
  static const double none = 0;
  static const double low = 1;
  static const double medium = 2;
  static const double high = 4;
}

/// Minimum interactive sizes (accessibility, design review 6A).
abstract final class AppSizes {
  /// Everything tappable.
  static const double tapTarget = 48;

  /// Primary controls: the mic and main buttons.
  static const double primaryControl = 56;

  /// The mic button's diameter.
  static const double micButton = 64;
}

/// Font stack. Fonts are not bundled yet (a later localization step), so the
/// platform falls back until they are added to `pubspec.yaml`.
abstract final class AppFonts {
  static const String family = 'Noto Sans';
  static const List<String> fallback = [
    'Inter',
    'Noto Sans Devanagari',
    'Noto Sans Oriya',
    'Noto Sans Bengali',
    'Noto Sans Telugu',
  ];
}
