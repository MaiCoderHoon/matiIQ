import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/theme/tokens.dart';
import '../../features/sell_smart/mandi_repository.dart';
import '../../l10n/app_localizations.dart';
import '../motion/count_up.dart';
import '../motion/entrance.dart';
import 'app_icon.dart';

/// A crop's name in the current language.
extension CropLabel on Crop {
  String label(AppLocalizations l10n) => switch (this) {
    Crop.paddy => l10n.cropPaddy,
    Crop.wheat => l10n.cropWheat,
    Crop.maize => l10n.cropMaize,
    Crop.tomato => l10n.cropTomato,
    Crop.onion => l10n.cropOnion,
  };
}

/// Rupees, rounded to a whole rupee, grouped the way the current language
/// groups digits: `₹2,090`. [symbol] false gives the bare number for screen
/// readers, which say "rupees" themselves.
String formatRupees(AppLocalizations l10n, num amount, {bool symbol = true}) {
  final whole = amount.round();
  return symbol
      ? NumberFormat.currency(
          locale: l10n.localeName,
          symbol: '₹',
          decimalDigits: 0,
        ).format(whole)
      : NumberFormat.decimalPattern(l10n.localeName).format(whole);
}

/// The day a price is from, short: `15 Dec`.
String formatPriceDay(AppLocalizations l10n, DateTime day) =>
    DateFormat.MMMd(l10n.localeName).format(day);

/// The one-line reason behind a verdict.
String verdictReasonText(AppLocalizations l10n, SellVerdict verdict) {
  final percent = verdict.averageGapPercent.abs();
  return switch (verdict.reason) {
    VerdictReason.low => l10n.reasonLow(percent),
    VerdictReason.normal => l10n.reasonNormal,
    VerdictReason.high => l10n.reasonHigh(percent),
  };
}

/// The price verdict: an icon plus the words "Sell now" or "Hold" (never
/// colour alone), the crop's price, the mandi it is from and a one-line reason.
///
/// The voice chat passes [onSeeMandiList] to add a button that opens Sell
/// Smart; the card on Sell Smart itself passes none (design decision 9A).
class VerdictCard extends StatelessWidget {
  const VerdictCard({
    super.key,
    required this.crop,
    required this.price,
    required this.mandiName,
    required this.verdict,
    this.onSeeMandiList,
  });

  final Crop crop;

  /// Rupees per quintal.
  final int price;
  final String mandiName;
  final SellVerdict verdict;
  final VoidCallback? onSeeMandiList;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final sellNow = verdict.action == VerdictAction.sellNow;
    final word = sellNow ? l10n.verdictSellNow : l10n.verdictHold;
    final reason = verdictReasonText(l10n, verdict);

    // The card reads as one sentence; the button below stays its own control.
    final summary = Semantics(
      container: true,
      label: l10n.verdictSummary(
        word,
        crop.label(l10n),
        formatRupees(l10n, price, symbol: false),
        mandiName,
        reason,
      ),
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              color: AppColors.primary,
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  Entrance(
                    order: 3,
                    offset: Offset.zero,
                    scaleFrom: 0,
                    curve: Curves.elasticOut,
                    child: Icon(
                      sellNow ? Icons.check_circle : Icons.pause_circle,
                      color: AppColors.onPrimary,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      word,
                      style: text.titleLarge?.copyWith(
                        color: AppColors.onPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(crop.label(l10n), style: text.titleMedium),
                  const SizedBox(height: AppSpacing.sm),
                  DecoratedBox(
                    decoration: const BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: AppColors.accent, width: 4),
                      ),
                    ),
                    child: CountUp(
                      value: price,
                      format: (v) => formatRupees(l10n, v),
                      style: text.displayLarge,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(l10n.perQuintal, style: text.bodySmall),
                  Text(l10n.mandiLine(mandiName), style: text.bodySmall),
                  const SizedBox(height: AppSpacing.md),
                  Text(reason, style: text.bodyLarge),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    return Material(
      color: AppColors.surface,
      elevation: AppElevation.medium,
      shadowColor: AppColors.shadow,
      borderRadius: BorderRadius.circular(AppRadius.card),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          summary,
          if (onSeeMandiList != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                0,
                AppSpacing.md,
                AppSpacing.md,
              ),
              child: FilledButton.icon(
                onPressed: onSeeMandiList,
                icon: const AppIcon(AppIcons.forward),
                iconAlignment: IconAlignment.end,
                label: Text(l10n.seeMandiList),
              ),
            ),
        ],
      ),
    );
  }
}
