import 'package:bhoomiiq/core/theme/app_theme.dart';
import 'package:bhoomiiq/core/theme/tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Golden for the theme: swatches, type scale, controls, cards and radii on one
/// sheet. Regenerate with `flutter test --update-goldens test/theme`.
///
/// `flutter test` renders every font as the Ahem test font, so this golden
/// proves colour, size, spacing, radius and elevation, not glyph shapes.
void main() {
  testWidgets('theme sheet matches the golden', (tester) async {
    tester.view.physicalSize = const Size(480, 1100);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const _ThemeSheet());
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(_ThemeSheet),
      matchesGoldenFile('goldens/theme_sheet.png'),
    );
  });
}

class _ThemeSheet extends StatelessWidget {
  const _ThemeSheet();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const Scaffold(body: _Sheet()),
    );
  }
}

class _Sheet extends StatelessWidget {
  const _Sheet();

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    const gap = SizedBox(height: AppSpacing.md);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Colours', style: t.headlineSmall),
          const SizedBox(height: AppSpacing.sm),
          const Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              _Swatch('primary', AppColors.primary, AppColors.onPrimary),
              _Swatch('second', AppColors.secondary, AppColors.onPrimary),
              _Swatch('accent', AppColors.accent, AppColors.ink),
              _Swatch('soil', AppColors.soil, AppColors.onPrimary),
              _Swatch('alert', AppColors.alert, AppColors.onPrimary),
              _Swatch('surface', AppColors.surface, AppColors.ink),
              _Swatch('backgr', AppColors.background, AppColors.ink),
              _Swatch('dark', AppColors.primaryDark, AppColors.onPrimary),
              _Swatch('sage', AppColors.sage, AppColors.ink),
              _Swatch('soft', AppColors.sageSoft, AppColors.ink),
              _Swatch('ink', AppColors.ink, AppColors.surface),
            ],
          ),
          gap,
          Text('Type scale', style: t.headlineSmall),
          const SizedBox(height: AppSpacing.sm),
          Text('2,090', style: t.displaySmall),
          Text('Heading', style: t.headlineSmall),
          Text('Title', style: t.titleLarge),
          Text('Body text', style: t.bodyLarge),
          Text('Secondary', style: t.bodyMedium),
          Text('Caption', style: t.bodySmall),
          gap,
          Text('Controls', style: t.headlineSmall),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              FilledButton(onPressed: () {}, child: const Text('Sell')),
              const FilledButton(onPressed: null, child: Text('Off')),
              OutlinedButton(onPressed: () {}, child: const Text('Mandi')),
              TextButton(onPressed: () {}, child: const Text('Back')),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              ActionChip(onPressed: () {}, label: const Text('Wheat')),
              FilterChip(
                selected: true,
                onSelected: (_) {},
                label: const Text('Paddy'),
                labelStyle: t.labelLarge?.copyWith(color: AppColors.onPrimary),
                checkmarkColor: AppColors.onPrimary,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          const TextField(decoration: InputDecoration(hintText: 'Type here')),
          gap,
          Text('Cards', style: t.headlineSmall),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            width: double.infinity,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Text('Card, elevation 1', style: t.bodyLarge),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            width: double.infinity,
            child: Card(
              elevation: AppElevation.medium,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Text('Verdict, elevation 2', style: t.bodyLarge),
              ),
            ),
          ),
          gap,
          Text('Radius 8 / 12 / 16 / 24', style: t.headlineSmall),
          const SizedBox(height: AppSpacing.sm),
          const Row(
            children: [
              _RadiusBox(AppRadius.sm),
              SizedBox(width: AppSpacing.md),
              _RadiusBox(AppRadius.input),
              SizedBox(width: AppSpacing.md),
              _RadiusBox(AppRadius.card),
              SizedBox(width: AppSpacing.md),
              _RadiusBox(AppRadius.pill),
            ],
          ),
        ],
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch(this.label, this.color, this.onColor);

  final String label;
  final Color color;
  final Color onColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 96,
      height: 64,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: AppColors.line),
      ),
      child: Text(
        label,
        style: Theme.of(
          context,
        ).textTheme.bodySmall?.copyWith(color: onColor, fontSize: 16),
        maxLines: 1,
        overflow: TextOverflow.clip,
      ),
    );
  }
}

class _RadiusBox extends StatelessWidget {
  const _RadiusBox(this.radius);

  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}
