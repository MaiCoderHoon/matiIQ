import 'package:bhoomiiq/core/theme/app_theme.dart';
import 'package:bhoomiiq/core/theme/tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// WCAG contrast ratio between two opaque colours.
double contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  final theme = AppTheme.light;
  final scheme = theme.colorScheme;

  group('colour scheme is explicit, not generated from a seed', () {
    test('uses the board colours exactly', () {
      expect(scheme.brightness, Brightness.light);
      expect(scheme.primary, AppColors.primary);
      expect(scheme.secondary, AppColors.secondary);
      expect(scheme.tertiary, AppColors.soil);
      expect(scheme.error, AppColors.alert);
      expect(scheme.surface, AppColors.surface);
      expect(scheme.onSurface, AppColors.ink);
      expect(theme.scaffoldBackgroundColor, AppColors.background);
    });

    test('is light only and uses Material 3', () {
      expect(theme.brightness, Brightness.light);
      expect(theme.useMaterial3, isTrue);
    });
  });

  group('type scale', () {
    final styles = <String, TextStyle?>{
      'displayLarge': theme.textTheme.displayLarge,
      'displayMedium': theme.textTheme.displayMedium,
      'displaySmall': theme.textTheme.displaySmall,
      'headlineLarge': theme.textTheme.headlineLarge,
      'headlineMedium': theme.textTheme.headlineMedium,
      'headlineSmall': theme.textTheme.headlineSmall,
      'titleLarge': theme.textTheme.titleLarge,
      'titleMedium': theme.textTheme.titleMedium,
      'titleSmall': theme.textTheme.titleSmall,
      'bodyLarge': theme.textTheme.bodyLarge,
      'bodyMedium': theme.textTheme.bodyMedium,
      'bodySmall': theme.textTheme.bodySmall,
      'labelLarge': theme.textTheme.labelLarge,
      'labelMedium': theme.textTheme.labelMedium,
      'labelSmall': theme.textTheme.labelSmall,
    };

    test('every style is one of 32/24/20/18/16 sp and none is below 16', () {
      for (final e in styles.entries) {
        expect(
          const [32.0, 24.0, 20.0, 18.0, 16.0],
          contains(e.value!.fontSize),
          reason: '${e.key} is ${e.value!.fontSize} sp',
        );
      }
    });

    test('maps the five roles to the DESIGN.md sizes and weights', () {
      expect(theme.textTheme.displaySmall!.fontSize, 32);
      expect(theme.textTheme.displaySmall!.fontWeight, FontWeight.w800);
      expect(theme.textTheme.headlineSmall!.fontSize, 24);
      expect(theme.textTheme.headlineSmall!.fontWeight, FontWeight.w700);
      expect(theme.textTheme.titleLarge!.fontSize, 20);
      expect(theme.textTheme.titleLarge!.fontWeight, FontWeight.w600);
      expect(theme.textTheme.bodyLarge!.fontSize, 18);
      expect(theme.textTheme.bodyLarge!.fontWeight, FontWeight.w400);
      expect(theme.textTheme.bodyLarge!.height, 1.6);
      expect(theme.textTheme.bodyMedium!.fontSize, 16);
      expect(theme.textTheme.bodyMedium!.fontWeight, FontWeight.w400);
    });

    test('text keeps line height >= 1.5 for Devanagari, Odia and Telugu', () {
      for (final name in const [
        'headlineLarge',
        'headlineMedium',
        'headlineSmall',
        'titleLarge',
        'titleMedium',
        'titleSmall',
        'bodyLarge',
        'bodyMedium',
        'bodySmall',
        'labelLarge',
        'labelMedium',
        'labelSmall',
      ]) {
        expect(styles[name]!.height, greaterThanOrEqualTo(1.5), reason: name);
      }
    });

    test('key numbers use tabular figures', () {
      expect(
        theme.textTheme.displaySmall!.fontFeatures,
        contains(const FontFeature.tabularFigures()),
      );
    });

    test('font stack is Noto Sans, then Inter, then the Indic scripts', () {
      final s = theme.textTheme.bodyLarge!;
      expect(s.fontFamily, 'Noto Sans');
      expect(s.fontFamilyFallback, [
        'Inter',
        'Noto Sans Devanagari',
        'Noto Sans Oriya',
        'Noto Sans Bengali',
        'Noto Sans Telugu',
      ]);
    });
  });

  group('contrast (WCAG 4.5:1 for text, 3:1 for control outlines)', () {
    void atLeast(String name, Color fg, Color bg, double min) {
      test(name, () {
        expect(contrast(fg, bg), greaterThanOrEqualTo(min));
      });
    }

    atLeast('ink on surface', AppColors.ink, AppColors.surface, 4.5);
    atLeast('ink on background', AppColors.ink, AppColors.background, 4.5);
    atLeast(
      'ink-secondary on surface',
      AppColors.inkSecondary,
      AppColors.surface,
      4.5,
    );
    atLeast(
      'ink-secondary on background',
      AppColors.inkSecondary,
      AppColors.background,
      4.5,
    );
    atLeast(
      'on-primary on primary',
      AppColors.onPrimary,
      AppColors.primary,
      4.5,
    );
    atLeast(
      'on-primary on secondary',
      AppColors.onPrimary,
      AppColors.secondary,
      4.5,
    );
    atLeast('on-primary on soil', AppColors.onPrimary, AppColors.soil, 4.5);
    atLeast('on-primary on alert', AppColors.onPrimary, AppColors.alert, 4.5);
    atLeast(
      'primary on surface (outlined buttons)',
      AppColors.primary,
      AppColors.surface,
      4.5,
    );
    atLeast(
      'primary on background (text buttons on the screen)',
      AppColors.primary,
      AppColors.background,
      4.5,
    );
    atLeast(
      'primary on sage-soft (outlined buttons on hero cards)',
      AppColors.primary,
      AppColors.sageSoft,
      4.5,
    );
    atLeast(
      'primary-dark on sage (active navigation label)',
      AppColors.primaryDark,
      AppColors.sage,
      4.5,
    );
    atLeast(
      'secondary on sage (active navigation icon)',
      AppColors.secondary,
      AppColors.sage,
      4.5,
    );
    atLeast('ink on sage (chat bubbles)', AppColors.ink, AppColors.sage, 4.5);
    atLeast(
      'ink-secondary on sage (captions)',
      AppColors.inkSecondary,
      AppColors.sage,
      4.5,
    );
    atLeast(
      'ink-secondary on sage-soft (hero card captions)',
      AppColors.inkSecondary,
      AppColors.sageSoft,
      4.5,
    );
    atLeast(
      'alert on surface (error text)',
      AppColors.alert,
      AppColors.surface,
      4.5,
    );
    atLeast(
      'disabled ink on disabled surface',
      AppColors.disabledInk,
      AppColors.disabledSurface,
      4.5,
    );
    atLeast(
      'ink on accent (text on amber uses ink)',
      AppColors.ink,
      AppColors.accent,
      4.5,
    );
    atLeast(
      'surface on ink (snackbar text)',
      AppColors.surface,
      AppColors.ink,
      4.5,
    );
    atLeast(
      'accent on ink (snackbar action)',
      AppColors.accent,
      AppColors.ink,
      4.5,
    );
    atLeast(
      'control outline on surface',
      AppColors.control,
      AppColors.surface,
      3,
    );
  });

  group('tap targets', () {
    Future<Size> sizeOf(WidgetTester tester, Widget child, Finder f) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(body: Center(child: child)),
        ),
      );
      return tester.getSize(f);
    }

    testWidgets('filled and outlined buttons are at least 56 tall', (
      tester,
    ) async {
      final filled = await sizeOf(
        tester,
        FilledButton(onPressed: () {}, child: const Text('Go')),
        find.byType(FilledButton),
      );
      final outlined = await sizeOf(
        tester,
        OutlinedButton(onPressed: () {}, child: const Text('Go')),
        find.byType(OutlinedButton),
      );
      expect(filled.height, greaterThanOrEqualTo(AppSizes.primaryControl));
      expect(outlined.height, greaterThanOrEqualTo(AppSizes.primaryControl));
    });

    testWidgets('text buttons, icon buttons and chips are at least 48 tall', (
      tester,
    ) async {
      final text = await sizeOf(
        tester,
        TextButton(onPressed: () {}, child: const Text('Go')),
        find.byType(TextButton),
      );
      final icon = await sizeOf(
        tester,
        IconButton(onPressed: () {}, icon: const Icon(Icons.mic)),
        find.byType(IconButton),
      );
      final chip = await sizeOf(
        tester,
        ActionChip(onPressed: () {}, label: const Text('Go')),
        find.byType(ActionChip),
      );
      expect(text.height, greaterThanOrEqualTo(AppSizes.tapTarget));
      expect(icon.height, greaterThanOrEqualTo(AppSizes.tapTarget));
      expect(icon.width, greaterThanOrEqualTo(AppSizes.tapTarget));
      expect(chip.height, greaterThanOrEqualTo(AppSizes.tapTarget));
    });
  });

  group('shape and elevation', () {
    test('buttons and inputs use radius 12, cards 16, chips 24', () {
      RoundedRectangleBorder? shapeOf(ButtonStyle? s) =>
          s?.shape?.resolve({}) as RoundedRectangleBorder?;
      expect(
        shapeOf(theme.filledButtonTheme.style)!.borderRadius,
        BorderRadius.circular(AppRadius.input),
      );
      expect(
        (theme.cardTheme.shape! as RoundedRectangleBorder).borderRadius,
        BorderRadius.circular(AppRadius.card),
      );
      expect(
        (theme.chipTheme.shape! as RoundedRectangleBorder).borderRadius,
        BorderRadius.circular(AppRadius.pill),
      );
      final border = theme.inputDecorationTheme.border! as OutlineInputBorder;
      expect(border.borderRadius, BorderRadius.circular(AppRadius.input));
    });

    test('cards sit at elevation 1 with a green-tinted shadow', () {
      expect(theme.cardTheme.elevation, AppElevation.low);
      expect(theme.cardTheme.shadowColor, AppColors.shadow);
      expect(theme.cardTheme.surfaceTintColor, Colors.transparent);
    });
  });
}
