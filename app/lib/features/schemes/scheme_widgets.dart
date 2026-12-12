import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';
import '../../l10n/app_localizations.dart';

/// The card both Scheme Finder screens use: a surface card with a sage edge,
/// the same as the price panel on Sell Smart and the crop cards on Soil
/// Advisor. With [onTap] it is a button at least 56 dp tall.
class SchemeSurface extends StatelessWidget {
  const SchemeSurface({super.key, required this.child, this.onTap});

  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.hero),
      side: const BorderSide(color: AppColors.sage, width: 1.5),
    );
    return Semantics(
      button: onTap != null,
      child: Material(
        color: AppColors.surface,
        shape: shape,
        child: InkWell(
          customBorder: shape,
          onTap: onTap,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: onTap == null ? 0 : AppSizes.primaryControl,
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

/// A line of text that a screen reader announces when it appears, such as an
/// empty list or a missing scheme.
class SchemeMessage extends StatelessWidget {
  const SchemeMessage(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Text(message, style: Theme.of(context).textTheme.bodyLarge),
    );
  }
}

class SchemeLoading extends StatelessWidget {
  const SchemeLoading({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      liveRegion: true,
      child: Column(
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: AppSpacing.md),
          Text(
            l10n.schemesLoading,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }
}

/// The catalogue could not be read: says so and offers a retry.
class SchemeError extends StatelessWidget {
  const SchemeError({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          liveRegion: true,
          child: Text(
            l10n.schemesError,
            style: Theme.of(
              context,
            ).textTheme.bodyLarge?.copyWith(color: AppColors.alert),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        FilledButton(onPressed: onRetry, child: Text(l10n.retry)),
      ],
    );
  }
}
