import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';
import '../../shared/motion/entrance.dart';
import '../../shared/motion/looping.dart';
import '../../shared/motion/motion.dart';
import '../../shared/widgets/art.dart';
import '../../shared/widgets/brand_app_bar.dart' show BrandMark;
import '../../shared/widgets/living_art.dart';
import '../../shared/widgets/sky.dart';

/// The app's opening picture: a morning sky over the fields, with the first
/// letter of each language rising on a balloon, above the screen's title.
class LanguageHero extends StatelessWidget {
  const LanguageHero({super.key, required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  static const double _skyHeight = 232;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      children: [
        SizedBox(
          height: _skyHeight + MediaQuery.paddingOf(context).top,
          child: Stack(
            children: [
              const Positioned.fill(child: LivingSky(birds: true)),
              const Positioned.fill(child: _LetterBalloons()),
              const Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 64,
                child: HillsArt(),
              ),
              const Positioned(
                left: -14,
                bottom: -4,
                child: Entrance.onOpen(
                  order: 2,
                  offset: Offset(0, 90),
                  child: PaddyArt(size: 132, left: true),
                ),
              ),
              const Positioned(
                right: -4,
                bottom: -2,
                child: Entrance.onOpen(
                  order: 3,
                  offset: Offset(0, 90),
                  child: PaddyArt(size: 112),
                ),
              ),
              Align(
                alignment: const Alignment(0, 0.5),
                child: Entrance.onOpen(
                  offset: const Offset(0, -60),
                  scaleFrom: 0.3,
                  curve: Motion.overshoot,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical: AppSpacing.md,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      boxShadow: const [
                        BoxShadow(
                          color: AppColors.shadow,
                          blurRadius: 24,
                          offset: Offset(0, 10),
                        ),
                      ],
                    ),
                    child: const BrandMark(),
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            0,
          ),
          child: Entrance.onOpen(
            order: 2,
            child: Column(
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: text.headlineSmall?.copyWith(
                      color: AppColors.primaryDark,
                      fontWeight: FontWeight.w800,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  subtitle,
                  style: text.bodySmall,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// One letter each from the scripts the app speaks, on hot-air balloons.
class _LetterBalloons extends StatelessWidget {
  const _LetterBalloons();

  static const _balloons = [
    ('अ', 0.13, 0.00, 1.0, Art.balloonRed),
    ('ଅ', 0.34, 0.42, 0.78, Art.balloonGold),
    ('A', 0.53, 0.76, 0.66, Art.balloonGreen),
    ('অ', 0.69, 0.22, 0.84, Art.balloonBlue),
    ('అ', 0.88, 0.58, 1.0, Art.balloonLime),
  ];

  static const double _width = 62;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: LayoutBuilder(
      builder: (context, box) => Looping(
        period: const Duration(seconds: 26),
        rest: 0.5,
        builder: (context, t, _) => Stack(
          children: [
            for (final (letter, x, phase, scale, art) in _balloons)
              _place(context, box, (t + phase) % 1, x, scale, art, letter),
          ],
        ),
      ),
    ),
  );

  Widget _place(
    BuildContext context,
    BoxConstraints box,
    double p,
    double x,
    double scale,
    Art art,
    String letter,
  ) {
    final sway = math.sin(p * math.pi * 6);
    final width = _width * scale;
    return Positioned(
      left: box.maxWidth * x - width / 2 + 9 * sway,
      top: box.maxHeight - (box.maxHeight + 90) * p,
      child: Transform.rotate(
        angle: 0.05 * sway,
        child: SizedBox(
          width: width,
          height: width * art.ratio,
          child: Stack(
            children: [
              ArtImage(art, width: width),
              Align(
                alignment: const Alignment(0, -0.5),
                child: Text(
                  letter,
                  textScaler: TextScaler.noScaling,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppColors.surface,
                    fontSize: 26 * scale,
                    fontWeight: FontWeight.w800,
                    height: 1.2,
                    shadows: const [
                      Shadow(
                        color: AppColors.ink,
                        blurRadius: 5,
                        offset: Offset(0, 1),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
