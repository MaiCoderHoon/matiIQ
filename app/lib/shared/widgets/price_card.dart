import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';
import '../motion/looping.dart';
import '../motion/pressable.dart';
import 'app_icon.dart';

/// Home's price card: the green card with a soft shine. A small icon chip and
/// label sit on top, the price is the biggest thing in it, and a round arrow
/// says it opens Sell Smart.
///
/// It reads as one sentence to a screen reader ([semanticsLabel]).
class PriceCard extends StatelessWidget {
  const PriceCard({
    super.key,
    required this.icon,
    required this.title,
    required this.amount,
    required this.semanticsLabel,
    this.amountBuilder,
    this.caption,
    this.onTap,
  });

  final Widget icon;
  final String title;
  final String amount;

  /// Draws [amount] when it should move, such as a number that rolls up.
  final Widget Function(TextStyle? style)? amountBuilder;
  final String? caption;
  final String semanticsLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final amountStyle = text.displaySmall?.copyWith(color: AppColors.onPrimary);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.hero),
      side: BorderSide.none,
    );
    return Semantics(
      container: true,
      button: onTap != null,
      label: semanticsLabel,
      excludeSemantics: true,
      child: Pressable(
        pressed: 0.98,
        child: Material(
          color: AppColors.primary,
          elevation: AppElevation.high,
          shadowColor: AppColors.shadow,
          shape: shape,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            customBorder: shape,
            onTap: onTap,
            child: Stack(
              children: [
                const Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [AppColors.primary, AppColors.primaryDark],
                      ),
                    ),
                  ),
                ),
                const Positioned.fill(child: _Sheen()),
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 32,
                                  height: 32,
                                  decoration: BoxDecoration(
                                    color: AppColors.onPrimary.withValues(
                                      alpha: 0.16,
                                    ),
                                    borderRadius: BorderRadius.circular(
                                      AppRadius.sm,
                                    ),
                                  ),
                                  child: IconTheme(
                                    data: const IconThemeData(
                                      size: 20,
                                      color: AppColors.onPrimary,
                                    ),
                                    child: icon,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Expanded(
                                  child: Text(
                                    title,
                                    style: text.labelLarge?.copyWith(
                                      color: AppColors.onPrimary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            amountBuilder?.call(amountStyle) ??
                                Text(amount, style: amountStyle),
                            if (caption != null) ...[
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                caption!,
                                style: text.bodyMedium?.copyWith(
                                  color: AppColors.onPrimary,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (onTap != null) ...[
                        const SizedBox(width: AppSpacing.sm),
                        Container(
                          width: AppSizes.tapTarget,
                          height: AppSizes.tapTarget,
                          decoration: BoxDecoration(
                            color: AppColors.onPrimary.withValues(alpha: 0.18),
                            shape: BoxShape.circle,
                          ),
                          child: const AppIcon(
                            AppIcons.forward,
                            color: AppColors.onPrimary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A soft band of light that crosses the card now and then.
class _Sheen extends StatelessWidget {
  const _Sheen();

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: Looping(
      period: const Duration(seconds: 5),
      builder: (context, t, _) {
        // It crosses in the first third, then waits out of sight.
        final x = -2 + 12 * t;
        return DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment(x - 0.7, -1),
              end: Alignment(x + 0.7, 1),
              colors: [
                AppSkyColors.cloud.withValues(alpha: 0),
                AppSkyColors.cloud.withValues(alpha: 0.14),
                AppSkyColors.cloud.withValues(alpha: 0),
              ],
            ),
          ),
        );
      },
    ),
  );
}
