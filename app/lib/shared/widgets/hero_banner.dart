import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';
import '../motion/looping.dart';
import '../motion/pressable.dart';
import 'app_icon.dart';

/// The solid green banner that carries one key number: an icon tile, a title,
/// the number and an optional caption, with an arrow when it can be tapped.
///
/// It reads as one sentence to a screen reader ([semanticsLabel]).
class HeroBanner extends StatelessWidget {
  const HeroBanner({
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
    const onBanner = AppColors.onPrimary;
    return Semantics(
      container: true,
      button: onTap != null,
      label: semanticsLabel,
      excludeSemantics: true,
      child: Pressable(
        pressed: 0.97,
        child: Material(
          color: AppColors.primary,
          elevation: AppElevation.high,
          shadowColor: AppColors.shadow,
          borderRadius: BorderRadius.circular(AppRadius.hero),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Ink(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.primary, AppColors.primaryDark],
                ),
              ),
              child: Stack(
                children: [
                  const Positioned.fill(child: _Sheen()),
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Row(
                      children: [
                        Container(
                          width: AppSizes.primaryControl,
                          height: AppSizes.primaryControl,
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(
                              AppRadius.input,
                            ),
                          ),
                          child: IconTheme(
                            data: const IconThemeData(
                              size: 32,
                              color: AppColors.secondary,
                            ),
                            child: icon,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                title,
                                style: text.titleLarge?.copyWith(
                                  color: onBanner,
                                ),
                              ),
                              amountBuilder?.call(
                                    text.displaySmall?.copyWith(
                                      color: onBanner,
                                    ),
                                  ) ??
                                  Text(
                                    amount,
                                    style: text.displaySmall?.copyWith(
                                      color: onBanner,
                                    ),
                                  ),
                              if (caption != null)
                                Text(
                                  caption!,
                                  style: text.bodyMedium?.copyWith(
                                    color: onBanner,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        if (onTap != null) ...[
                          const SizedBox(width: AppSpacing.sm),
                          Container(
                            width: AppSizes.tapTarget,
                            height: AppSizes.tapTarget,
                            decoration: const BoxDecoration(
                              color: AppColors.onPrimary,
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
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A band of light that crosses the banner now and then.
class _Sheen extends StatelessWidget {
  const _Sheen();

  @override
  Widget build(BuildContext context) => Looping(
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
  );
}
