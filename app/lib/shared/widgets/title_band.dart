import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';
import '../motion/entrance.dart';
import 'art.dart';
import 'sky.dart';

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
    this.onSubtitleTap,
    this.subtitleTapHint,
    this.art = BandArt.paddy,
    this.sky = SkyTime.dawn,
  });

  final String title;
  final String? subtitle;

  /// Makes the subtitle a button that does this, and [subtitleTapHint] says.
  final VoidCallback? onSubtitleTap;
  final String? subtitleTapHint;
  final BandArt art;
  final SkyTime sky;

  static const double _artSize = 112;
  static const double _hillsHeight = 40;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(
        bottom: Radius.circular(AppRadius.hero),
      ),
      child: Stack(
        children: [
          Positioned.fill(child: LivingSky(time: sky)),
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
              child: Entrance.onOpen(
                offset: const Offset(-24, 0),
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
                      if (onSubtitleTap == null)
                        Text(subtitle!, style: text.bodyMedium)
                      else
                        Semantics(
                          button: true,
                          hint: subtitleTapHint,
                          child: InkWell(
                            onTap: onSubtitleTap,
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(
                                minHeight: AppSizes.tapTarget,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Flexible(
                                    child: Text(
                                      subtitle!,
                                      style: text.bodyMedium,
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.xs),
                                  const Icon(Icons.edit_location_alt_outlined),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A screen's scrolling body with a [TitleBand] on top. The band spans the
/// full width and scrolls away with the content, so at large text it never
/// squeezes the screen; [padding] applies to the content below it only.
class BandedList extends StatelessWidget {
  const BandedList({
    super.key,
    required this.band,
    required List<Widget> children,
    this.padding = const EdgeInsets.all(AppSpacing.md),
    this.controller,
  }) : _children = children,
       _itemCount = null,
       _itemBuilder = null;

  const BandedList.builder({
    super.key,
    required this.band,
    required int itemCount,
    required NullableIndexedWidgetBuilder itemBuilder,
    this.padding = const EdgeInsets.all(AppSpacing.md),
    this.controller,
  }) : _children = null,
       _itemCount = itemCount,
       _itemBuilder = itemBuilder;

  /// How many children at the top arrive one after another.
  static const _staggered = 8;

  /// Usually a [TitleBand].
  final Widget band;
  final EdgeInsetsGeometry padding;
  final ScrollController? controller;
  final List<Widget>? _children;
  final int? _itemCount;
  final NullableIndexedWidgetBuilder? _itemBuilder;

  @override
  Widget build(BuildContext context) {
    final children = _children;
    return CustomScrollView(
      controller: controller,
      slivers: [
        SliverToBoxAdapter(child: band),
        SliverPadding(
          padding: padding,
          sliver: children != null
              ? SliverList.list(
                  children: [
                    for (final (i, child) in children.indexed)
                      if (i < _staggered)
                        Entrance.onOpen(
                          key: child.key == null ? null : ValueKey(child.key),
                          order: i + 1,
                          scaleFrom: 1,
                          child: child,
                        )
                      else
                        child,
                  ],
                )
              : SliverList.builder(
                  itemCount: _itemCount,
                  itemBuilder: _itemBuilder!,
                ),
        ),
      ],
    );
  }
}
