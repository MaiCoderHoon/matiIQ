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
  static const Color stalk = Color(0xFFC99A2E);
  static const Color hillNear = Color(0xFFC8DBB1);
  static const Color fieldFar = Color(0xFFB9D59A);
  static const Color trunk = Color(0xFF7A5A3A);
  static const Color wall = Color(0xFFF3E7CF);

  // Painted around the pictures, in their own light.
  static const Color fieldSun = Color(0xFF90AC29);
  static const Color fieldShade = Color(0xFF55791F);
  static const Color rain = Color(0xFF4F8FBF);
  static const Color goldLight = Color(0xFFFFE48A);
  static const Color gold = Color(0xFFE0A526);
  static const Color goldDark = Color(0xFF8F5F0E);
  static const Color roadFar = Color(0xFFB98E5E);
  static const Color roadNear = Color(0xFF8A603A);
  static const Color roadRut = Color(0xFF5F3F24);
  static const Color dust = Color(0xFFD9BC92);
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
  static const Color cloud = Color(0xE6FFFFFF);
  static const Color bird = Color(0xFF4A6A55);

  /// One sky per welcome page: overhead, then near the hills.
  static const Color speakTop = Color(0xFF8CC8EA);
  static const Color speakLow = Color(0xFFE9F4EC);
  static const Color sellTop = Color(0xFFFFC46B);
  static const Color sellLow = Color(0xFFFFF0CF);
  static const Color poolTop = Color(0xFF7DBDE8);
  static const Color poolLow = Color(0xFFFCEFD3);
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
