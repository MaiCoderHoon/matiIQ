import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// One icon from the BhoomiIQ icon set (`assets/icons/`).
///
/// Every file uses only colours from `tokens.dart`. A [tintable] icon is a
/// single shape, so it can take any colour; the others are drawn in several
/// colours and keep them.
enum AppIcons {
  sellSmart('sell_smart'),
  villagePool('village_pool'),
  cropDoctor('crop_doctor'),
  soilAdvisor('soil_advisor'),
  schemes('schemes', tintable: true),
  alerts('alerts'),
  weather('weather'),
  calendar('calendar'),
  mandiPrices('mandi_prices'),
  buyers('buyers_fpo', tintable: true),
  voiceChat('voice_chat', tintable: true),
  profile('profile'),
  settings('settings', tintable: true),
  home('home', tintable: true),
  forward('forward', tintable: true),
  location('location', tintable: true),
  camera('camera', tintable: true),
  gallery('gallery', tintable: true),
  call('call', tintable: true),
  share('share', tintable: true);

  const AppIcons(String name, {this.tintable = false})
    : assetName = 'assets/icons/$name.svg';

  final String assetName;
  final bool tintable;
}

/// Draws an [AppIcons] at the size and colour of the surrounding
/// [IconTheme], the way an [Icon] does, so it can stand wherever an `Icon`
/// does (buttons, tiles, navigation).
///
/// A [color] (or the theme colour) only applies to a tintable icon; a
/// multi-colour icon always keeps its own colours. Pass [tint] to force a
/// single colour on any icon, which flattens it to a silhouette, so only use
/// it where that still reads.
class AppIcon extends StatelessWidget {
  const AppIcon(this.icon, {super.key, this.size, this.color, this.tint});

  final AppIcons icon;
  final double? size;
  final Color? color;
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    assert(
      color == null || icon.tintable,
      'color only applies to a single-shape icon; use tint to force one',
    );
    final theme = IconTheme.of(context);
    final side = size ?? theme.size ?? 24;
    final paint = tint ?? (icon.tintable ? (color ?? theme.color) : null);
    return SvgPicture.asset(
      icon.assetName,
      width: side,
      height: side,
      excludeFromSemantics: true,
      colorFilter: paint == null
          ? null
          : ColorFilter.mode(paint, BlendMode.srcIn),
    );
  }
}
