import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';
import 'art.dart';

/// Which drawing sits at the right of a [TitleBand].
enum BandArt { paddy, village, none }

/// The screen title and a one-line subtitle on a soft sage wash, with hills
/// along the bottom and a drawing at the right. It sits at the top of a
/// screen's scrolling content, under the [BrandAppBar], so at large text it
/// scrolls away instead of squeezing the content.
class TitleBand extends StatelessWidget {
  const TitleBand({
    super.key,
    required this.title,
    this.subtitle,
    this.art = BandArt.paddy,
  });

  final String title;
  final String? subtitle;
  final BandArt art;

  static const double _artSize = 112;
  static const double _hillsHeight = 40;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.background, AppColors.sageSoft],
        ),
      ),
      child: Stack(
        children: [
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: _hillsHeight,
            child: HillsArt(),
          ),
          if (art != BandArt.none)
            Positioned(
              right: 0,
              bottom: AppSpacing.xs,
              child: art == BandArt.paddy
                  ? const PaddyArt(size: _artSize)
                  : const VillageArt(width: 132),
            ),
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 120),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.sm,
                art == BandArt.none ? AppSpacing.md : _artSize + AppSpacing.sm,
                _hillsHeight + AppSpacing.sm,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Semantics(
                    header: true,
                    child: Text(title, style: text.headlineSmall),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text(subtitle!, style: text.bodySmall),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
