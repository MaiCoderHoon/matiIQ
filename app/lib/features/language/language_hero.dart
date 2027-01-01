import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';
import '../../shared/motion/entrance.dart';
import '../../shared/motion/looping.dart';
import '../../shared/motion/motion.dart';
import '../../shared/widgets/art.dart';
import '../../shared/widgets/brand_app_bar.dart' show BrandMark;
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
                height: 84,
                child: HillsArt(),
              ),
              const Positioned(
                left: -14,
                bottom: -4,
                child: Entrance.onOpen(
                  order: 2,
                  offset: Offset(0, 90),
                  child: PaddyArt(size: 120),
                ),
              ),
              const Positioned(
                right: -4,
                bottom: -2,
                child: Entrance.onOpen(
                  order: 3,
                  offset: Offset(0, 90),
                  child: PaddyArt(size: 96),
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

/// One letter each from the scripts the app speaks.
class _LetterBalloons extends StatelessWidget {
  const _LetterBalloons();

  static const _balloons = [
    ('अ', 0.14, 0.00, 1.0, AppColors.accent),
    ('ଅ', 0.34, 0.42, 0.8, AppArtColors.turban),
    ('A', 0.52, 0.74, 0.7, AppColors.primary),
    ('অ', 0.68, 0.22, 0.9, AppColors.soil),
    ('అ', 0.88, 0.58, 1.0, AppColors.secondary),
  ];

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: LayoutBuilder(
      builder: (context, box) => Looping(
        period: const Duration(seconds: 16),
        rest: 0.5,
        builder: (context, t, _) => Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            for (final (letter, x, phase, scale, color) in _balloons)
              _place(context, box, (t + phase) % 1, x, scale, color, letter),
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
    Color color,
    String letter,
  ) {
    final sway = 10 * math.sin(p * math.pi * 6);
    return Positioned(
      left: box.maxWidth * x - 20 + sway,
      top: box.maxHeight - (box.maxHeight + 80) * p,
      child: Transform.rotate(
        angle: sway * 0.012,
        child: Transform.scale(
          scale: scale,
          child: CustomPaint(
            painter: _BalloonPainter(color),
            child: SizedBox(
              width: 40,
              height: 48,
              child: Center(
                child: Text(
                  letter,
                  textScaler: TextScaler.noScaling,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: color == AppColors.accent
                        ? AppColors.ink
                        : AppColors.onPrimary,
                    height: 1.2,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BalloonPainter extends CustomPainter {
  const _BalloonPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    canvas.drawPath(
      Path()
        ..moveTo(w / 2, h)
        ..quadraticBezierTo(w / 2 - 8, h + 14, w / 2, h + 26),
      Paint()
        ..color = AppColors.inkSecondary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    final paint = Paint()..color = color;
    canvas.drawOval(Offset.zero & size, paint);
    canvas.drawPath(
      Path()
        ..moveTo(w / 2, h - 3)
        ..lineTo(w / 2 - 5, h + 4)
        ..lineTo(w / 2 + 5, h + 4)
        ..close(),
      paint,
    );
    canvas.drawOval(
      Rect.fromLTWH(w * 0.18, h * 0.14, w * 0.2, h * 0.24),
      Paint()..color = AppSkyColors.cloud.withValues(alpha: 0.45),
    );
  }

  @override
  bool shouldRepaint(_BalloonPainter old) => old.color != color;
}
