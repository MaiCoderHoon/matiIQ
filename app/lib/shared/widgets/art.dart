import 'package:flutter/material.dart';

import 'living_art.dart';

/// Decorative artwork. None of it carries meaning: every piece is excluded
/// from the semantics tree.

/// The BhoomiIQ logo mark.
class BrandLeaf extends StatelessWidget {
  const BrandLeaf({super.key, this.size = 28});

  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Image.asset(
      'assets/images/logo.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
    ),
  );
}

/// Ripe paddy swaying in a light wind. [left] leans it the other way.
class PaddyArt extends StatelessWidget {
  const PaddyArt({super.key, this.size = 112, this.left = false});

  final double size;
  final bool left;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: LivingArt(
      left ? Art.paddyLeft : Art.paddy,
      width: size,
      warp: Warps.sway,
    ),
  );
}

/// A village house under a tree, for the Village Pool title band.
class VillageArt extends StatelessWidget {
  const VillageArt({super.key, this.width = 140});

  final double width;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: LivingArt(
      Art.houseA,
      width: width,
      warp: Warps.tree,
      period: const Duration(seconds: 6),
    ),
  );
}

/// Misty hills over paddy fields, along the bottom of a box it fills.
class HillsArt extends StatelessWidget {
  const HillsArt({super.key});

  @override
  Widget build(BuildContext context) => SizedBox.expand(
    child: Image(
      image: Art.hills.image,
      fit: BoxFit.cover,
      alignment: Alignment.bottomCenter,
      filterQuality: FilterQuality.medium,
      excludeFromSemantics: true,
    ),
  );
}
