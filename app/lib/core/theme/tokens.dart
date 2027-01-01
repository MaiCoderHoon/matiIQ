import 'package:flutter/material.dart';

/// Design tokens for BhoomiIQ. Mirrors `DESIGN.md` at the repository root;
/// `test/theme/design_md_sync_test.dart` fails if the two drift apart.
/// Light theme only (eng review D3 A).

/// Colours.
///
/// The brand colours and the sage tints come from the approved screen
/// mockups. The derived group is chosen by us so text meets 4.5:1 contrast and
/// nothing is pure white or black. `primary` is a touch darker than the
/// mockup's green so it also passes as text on the page background.
abstract final class AppColors {
  // Sage-green palette, read from the approved screen mockups (2026-12-12).
  // It replaces the first palette that was transcribed from the UX board.
  static const Color primary = Color(0xFF41792F);
  static const Color secondary = Color(0xFF2F6B2A);
  static const Color accent = Color(0xFFF9A825);
  static const Color soil = Color(0xFF795548);
  static const Color alert = Color(0xFFD32F2F);
  static const Color surface = Color(0xFFFBFAF4);
  static const Color background = Color(0xFFF6F3EA);

  // Sage tints: pale fills behind dark text, never behind primary text.
  /// Headings, the wordmark and active navigation labels.
  static const Color primaryDark = Color(0xFF1F4D1C);

  /// Chat bubbles, the active navigation pill and the best-price row.
  static const Color sage = Color(0xFFE3EDD5);

  /// Tint for hero cards such as the voice card and the village pool card.
  static const Color sageSoft = Color(0xFFEEF3E5);

  // Derived.
  static const Color onPrimary = Color(0xFFF3FAF2);
  static const Color ink = Color(0xFF1D261C);
  static const Color inkSecondary = Color(0xFF556052);
  static const Color line = Color(0xFFE5E1D3);
  static const Color control = Color(0xFF7A8B7C);
  static const Color disabledSurface = Color(0xFFE4DDCB);
  static const Color disabledInk = Color(0xFF4F5D51);

  /// Green-tinted shadow: primary at 20% opacity. Shadows always carry a
  /// vertical offset plus soft blur, never a zero-offset halo.
  static const Color shadow = Color(0x3341792F);
}

/// Colours used only inside the drawn artwork (paddy, hills, village). They
/// never carry text and never style a control.
abstract final class AppArtColors {
  static const Color grain = Color(0xFFE0AE36);
  static const Color grainEdge = Color(0xFFB9861E);
  static const Color stalk = Color(0xFFC99A2E);
  static const Color bladeLight = Color(0xFF8CC065);
  static const Color blade = Color(0xFF7DB15A);
  static const Color bladeMid = Color(0xFF6EA34E);
  static const Color bladeDark = Color(0xFF5E9142);
  static const Color hillFar = Color(0xFFD9E6C7);
  static const Color hillNear = Color(0xFFC8DBB1);
  static const Color fieldFar = Color(0xFFB9D59A);
  static const Color fieldNear = Color(0xFF9DC679);
  static const Color treeLight = Color(0xFF9CC86F);
  static const Color tree = Color(0xFF8CBF62);
  static const Color treeDark = Color(0xFF76AD4F);
  static const Color trunk = Color(0xFF7A5A3A);
  static const Color roof = Color(0xFFA0522D);
  static const Color wall = Color(0xFFF3E7CF);
  static const Color door = Color(0xFF8A5A34);
  static const Color window = Color(0xFF9CB6C9);
  static const Color skin = Color(0xFFC68A5B);
  static const Color skinShade = Color(0xFFAD7347);
  static const Color mouth = Color(0xFF7A2E2A);
  static const Color turban = Color(0xFFE4572E);
  static const Color turbanShade = Color(0xFFBF3F1C);
}

/// The circle behind each Home tile's icon.
abstract final class AppTileColors {
  static const Color sell = Color(0xFFFFE9B8);
  static const Color pool = Color(0xFFD3EAF4);
  static const Color doctor = Color(0xFFDDF0D2);
  static const Color soil = Color(0xFFF1DDCB);
  static const Color schemes = Color(0xFFE6E0F5);
  static const Color alerts = Color(0xFFFBD9CF);
}

/// The living sky and the washes behind the first-run screens. Decoration only.
abstract final class AppSkyColors {
  static const Color dawnTop = Color(0xFFBFE3F2);
  static const Color dawnLow = Color(0xFFFDEBC4);
  static const Color noonTop = Color(0xFFA9DAF0);
  static const Color noonLow = Color(0xFFE7F4E4);
  static const Color duskTop = Color(0xFFF6C9A8);
  static const Color duskLow = Color(0xFFFCEBC9);
  static const Color sun = Color(0xFFFFC94D);
  static const Color sunGlow = Color(0x55FFC94D);
  static const Color cloud = Color(0xE6FFFFFF);
  static const Color bird = Color(0xFF4A6A55);

  /// One wash per welcome page.
  static const Color speak = Color(0xFFDDF0D2);
  static const Color sell = Color(0xFFFFEBBE);
  static const Color pool = Color(0xFFD5ECF5);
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

  /// Hero cards: the verdict banner, the voice card, the village pool card.
  static const double hero = 20;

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
