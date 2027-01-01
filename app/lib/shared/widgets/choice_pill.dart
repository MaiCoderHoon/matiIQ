import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';
import '../motion/pressable.dart';

/// One choice in a group of pills, such as a crop, a range or a filter. It is
/// at least [minHeight] tall, and the chosen one is filled and carries a tick,
/// so the choice never rests on colour alone.
class ChoicePill extends StatelessWidget {
  const ChoicePill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.minHeight = AppSizes.primaryControl,
    this.exclusive = true,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final double minHeight;

  /// Whether picking this one unpicks the others. False for a multi-choice
  /// group, such as the crops on the profile.
  final bool exclusive;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.pill),
      side: BorderSide(color: selected ? AppColors.primary : AppColors.line),
    );
    final color = selected ? AppColors.onPrimary : AppColors.ink;
    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: exclusive,
      child: Pressable(
        child: Material(
          color: selected ? AppColors.primary : AppColors.surface,
          shape: shape,
          child: InkWell(
            customBorder: shape,
            onTap: onTap,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: minHeight,
                minWidth: AppSizes.tapTarget,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (selected) ...[
                      Icon(Icons.check, size: 20, color: color),
                      const SizedBox(width: AppSpacing.xs),
                    ],
                    Flexible(
                      child: Text(
                        label,
                        style: Theme.of(
                          context,
                        ).textTheme.labelLarge?.copyWith(color: color),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
