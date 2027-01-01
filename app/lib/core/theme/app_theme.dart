import 'package:flutter/material.dart';

import '../../shared/motion/page_transitions.dart';
import 'tokens.dart';

/// The BhoomiIQ theme. Light only (eng review D3 A); every value comes from
/// [AppColors] and the other token classes, never from a generated palette.
class AppTheme {
  AppTheme._();

  /// Explicit light colour scheme built from the design tokens.
  static const ColorScheme lightColorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.primary,
    onPrimary: AppColors.onPrimary,
    primaryContainer: AppColors.primary,
    onPrimaryContainer: AppColors.onPrimary,
    secondary: AppColors.secondary,
    onSecondary: AppColors.onPrimary,
    secondaryContainer: AppColors.sage,
    onSecondaryContainer: AppColors.primaryDark,
    tertiary: AppColors.soil,
    onTertiary: AppColors.onPrimary,
    tertiaryContainer: AppColors.line,
    onTertiaryContainer: AppColors.ink,
    error: AppColors.alert,
    onError: AppColors.onPrimary,
    errorContainer: AppColors.surface,
    onErrorContainer: AppColors.alert,
    surface: AppColors.surface,
    onSurface: AppColors.ink,
    onSurfaceVariant: AppColors.inkSecondary,
    surfaceDim: AppColors.background,
    surfaceBright: AppColors.surface,
    surfaceContainerLowest: AppColors.surface,
    surfaceContainerLow: AppColors.surface,
    surfaceContainer: AppColors.surface,
    surfaceContainerHigh: AppColors.surface,
    surfaceContainerHighest: AppColors.line,
    outline: AppColors.control,
    outlineVariant: AppColors.line,
    shadow: AppColors.shadow,
    scrim: AppColors.ink,
    inverseSurface: AppColors.ink,
    onInverseSurface: AppColors.surface,
    inversePrimary: AppColors.accent,
    surfaceTint: Colors.transparent,
  );

  /// Type scale: 32 / 24 / 20 / 18 / 16 sp, nothing smaller. Line height is at
  /// least 1.5 so Devanagari, Odia and Telugu are not clipped.
  static TextStyle _style(
    double size,
    FontWeight weight, {
    double height = 1.5,
    Color color = AppColors.ink,
    List<FontFeature>? features,
  }) => TextStyle(
    fontFamily: AppFonts.family,
    fontFamilyFallback: AppFonts.fallback,
    fontSize: size,
    fontWeight: weight,
    height: height,
    color: color,
    fontFeatures: features,
  );

  static final TextTheme textTheme = TextTheme(
    // Key numbers (price, verdict): 32 sp ExtraBold, tabular figures.
    displayLarge: _style(
      32,
      FontWeight.w800,
      height: 1.25,
      features: const [FontFeature.tabularFigures()],
    ),
    displayMedium: _style(
      32,
      FontWeight.w800,
      height: 1.25,
      features: const [FontFeature.tabularFigures()],
    ),
    displaySmall: _style(
      32,
      FontWeight.w800,
      height: 1.25,
      features: const [FontFeature.tabularFigures()],
    ),
    // Headings: 24 sp Bold.
    headlineLarge: _style(24, FontWeight.w700),
    headlineMedium: _style(24, FontWeight.w700),
    headlineSmall: _style(24, FontWeight.w700),
    // Titles: 20 sp SemiBold.
    titleLarge: _style(20, FontWeight.w600),
    titleMedium: _style(18, FontWeight.w600),
    titleSmall: _style(16, FontWeight.w600),
    // Body: 18 sp Regular, line height 1.6.
    bodyLarge: _style(18, FontWeight.w400, height: 1.6),
    // Secondary: 16 sp Regular. bodyMedium is the default text style;
    // bodySmall is the tinted caption style.
    bodyMedium: _style(16, FontWeight.w400),
    bodySmall: _style(16, FontWeight.w400, color: AppColors.inkSecondary),
    // Labels (buttons, chips, navigation): 16 sp.
    labelLarge: _style(16, FontWeight.w600),
    labelMedium: _style(16, FontWeight.w500),
    labelSmall: _style(16, FontWeight.w500, color: AppColors.inkSecondary),
  );

  static RoundedRectangleBorder _shape(double radius) =>
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius));

  static ThemeData get light => ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: RisePageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.windows: RisePageTransitionsBuilder(),
        TargetPlatform.linux: RisePageTransitionsBuilder(),
        TargetPlatform.macOS: RisePageTransitionsBuilder(),
      },
    ),
    colorScheme: lightColorScheme,
    scaffoldBackgroundColor: AppColors.background,
    canvasColor: AppColors.background,
    dividerColor: AppColors.line,
    shadowColor: AppColors.shadow,
    textTheme: textTheme,
    primaryTextTheme: textTheme,
    appBarTheme: AppBarTheme(
      centerTitle: true,
      elevation: AppElevation.none,
      scrolledUnderElevation: AppElevation.none,
      backgroundColor: AppColors.background,
      foregroundColor: AppColors.ink,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: textTheme.titleLarge,
    ),
    cardTheme: CardThemeData(
      color: AppColors.surface,
      elevation: AppElevation.low,
      shadowColor: AppColors.shadow,
      surfaceTintColor: Colors.transparent,
      margin: EdgeInsets.zero,
      shape: _shape(AppRadius.card),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, AppSizes.primaryControl),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm,
        ),
        shape: _shape(AppRadius.input),
        textStyle: textTheme.labelLarge,
        disabledBackgroundColor: AppColors.disabledSurface,
        disabledForegroundColor: AppColors.disabledInk,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        minimumSize: const Size(64, AppSizes.primaryControl),
        shape: _shape(AppRadius.input),
        textStyle: textTheme.labelLarge,
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.primary,
        shadowColor: AppColors.shadow,
        elevation: AppElevation.low,
        disabledBackgroundColor: AppColors.disabledSurface,
        disabledForegroundColor: AppColors.disabledInk,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, AppSizes.primaryControl),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm,
        ),
        shape: _shape(AppRadius.input),
        textStyle: textTheme.labelLarge,
        foregroundColor: AppColors.primary,
        side: const BorderSide(color: AppColors.primary, width: 1.5),
        disabledForegroundColor: AppColors.disabledInk,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(64, AppSizes.tapTarget),
        shape: _shape(AppRadius.input),
        textStyle: textTheme.labelLarge,
        foregroundColor: AppColors.primary,
        disabledForegroundColor: AppColors.disabledInk,
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        minimumSize: const Size.square(AppSizes.tapTarget),
        foregroundColor: AppColors.ink,
      ),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: AppColors.surface,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.md,
      ),
      hintStyle: textTheme.bodyLarge?.copyWith(color: AppColors.control),
      labelStyle: textTheme.bodyMedium,
      errorStyle: textTheme.bodySmall?.copyWith(color: AppColors.alert),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.input),
        borderSide: const BorderSide(color: AppColors.control),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.input),
        borderSide: const BorderSide(color: AppColors.control),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.input),
        borderSide: const BorderSide(color: AppColors.primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.input),
        borderSide: const BorderSide(color: AppColors.alert),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.input),
        borderSide: const BorderSide(color: AppColors.alert, width: 2),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: AppColors.surface,
      selectedColor: AppColors.primary,
      disabledColor: AppColors.disabledSurface,
      side: const BorderSide(color: AppColors.line),
      shape: _shape(AppRadius.pill),
      labelStyle: textTheme.labelLarge,
      secondaryLabelStyle: textTheme.labelLarge?.copyWith(
        color: AppColors.onPrimary,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.md - AppSpacing.xs,
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      shadowColor: AppColors.shadow,
      elevation: AppElevation.high,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.pill),
        ),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      shadowColor: AppColors.shadow,
      elevation: AppElevation.high,
      shape: _shape(AppRadius.pill),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.ink,
      contentTextStyle: textTheme.bodyMedium?.copyWith(
        color: AppColors.surface,
      ),
      actionTextColor: AppColors.accent,
      shape: _shape(AppRadius.input),
    ),
    dividerTheme: const DividerThemeData(
      color: AppColors.line,
      thickness: 1,
      space: 1,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      shadowColor: AppColors.shadow,
      indicatorColor: AppColors.sage,
      elevation: AppElevation.medium,
      height: AppSizes.primaryControl + AppSpacing.lg,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.primaryDark,
              )
            : textTheme.labelMedium?.copyWith(color: AppColors.inkSecondary),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected)
              ? AppColors.secondary
              : AppColors.inkSecondary,
        ),
      ),
    ),
  );
}
