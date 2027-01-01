import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';
import '../motion/pressable.dart';

/// A Home service tile: the [icon] in a sage circle above its label. Grows with
/// its label, so at large text the row gets taller instead of overflowing.
class FeatureTile extends StatelessWidget {
  const FeatureTile({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.tint = AppColors.sage,
  });

  final Widget icon;
  final String label;
  final VoidCallback onTap;

  /// The circle behind the icon.
  final Color tint;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      child: Card(
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
          side: const BorderSide(color: AppColors.line),
        ),
        elevation: AppElevation.none,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 104),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xs,
                vertical: AppSpacing.md,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: AppSizes.primaryControl,
                    height: AppSizes.primaryControl,
                    decoration: BoxDecoration(
                      color: tint,
                      shape: BoxShape.circle,
                    ),
                    child: IconTheme(
                      data: const IconThemeData(
                        size: 32,
                        color: AppColors.secondary,
                      ),
                      child: icon,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
