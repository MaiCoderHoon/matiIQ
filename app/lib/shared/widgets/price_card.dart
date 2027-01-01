import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';
import '../motion/pressable.dart';
import 'app_icon.dart';

/// Home's price card: a quiet surface card that matches the voice and Today
/// cards. A small icon and label sit on top, the price is the biggest thing
/// in it, and a chevron says it opens Sell Smart.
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
    final amountStyle = text.displaySmall?.copyWith(
      color: AppColors.primaryDark,
    );
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.hero),
      side: const BorderSide(color: AppColors.sage, width: 1.5),
    );
    return Semantics(
      container: true,
      button: onTap != null,
      label: semanticsLabel,
      excludeSemantics: true,
      child: Pressable(
        pressed: 0.98,
        child: Material(
          color: AppColors.surface,
          shape: shape,
          child: InkWell(
            customBorder: shape,
            onTap: onTap,
            child: Padding(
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
                                color: AppColors.sageSoft,
                                borderRadius: BorderRadius.circular(
                                  AppRadius.sm,
                                ),
                              ),
                              child: IconTheme(
                                data: const IconThemeData(
                                  size: 20,
                                  color: AppColors.primary,
                                ),
                                child: icon,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Text(
                                title,
                                style: text.labelLarge?.copyWith(
                                  color: AppColors.inkSecondary,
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
                              color: AppColors.inkSecondary,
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
                      decoration: const BoxDecoration(
                        color: AppColors.sageSoft,
                        shape: BoxShape.circle,
                      ),
                      child: const AppIcon(
                        AppIcons.forward,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
