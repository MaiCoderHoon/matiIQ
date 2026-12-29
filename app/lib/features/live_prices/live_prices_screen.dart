import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_language.dart';
import '../../core/places.dart';
import '../../core/theme/tokens.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/brand_app_bar.dart';
import '../../shared/widgets/choice_pill.dart';
import '../../shared/widgets/title_band.dart';
import '../../shared/widgets/verdict_card.dart' show formatRupees;
import 'live_prices.dart';

/// Today's mandi prices from the government's Agmarknet data: commodity,
/// market, and the lowest, highest and usual price per quintal.
class LivePricesScreen extends ConsumerStatefulWidget {
  const LivePricesScreen({super.key});

  @override
  ConsumerState<LivePricesScreen> createState() => _LivePricesScreenState();
}

class _LivePricesScreenState extends ConsumerState<LivePricesScreen> {
  /// The commodity names the source uses, for the pills.
  static const _commodities = ['Rice', 'Maize', 'Potato', 'Onion', 'Tomato'];

  String? _commodity;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final query = LivePriceQuery(commodity: _commodity);

    return Scaffold(
      appBar: const BrandAppBar(),
      body: BandedList(
        band: TitleBand(
          title: l10n.livePricesTitle,
          subtitle: l10n.livePricesSubtitle,
          art: BandArt.none,
        ),
        children: [
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              ChoicePill(
                label: l10n.livePricesAll,
                selected: _commodity == null,
                onTap: () => setState(() => _commodity = null),
              ),
              for (final name in _commodities)
                ChoicePill(
                  label: name,
                  selected: _commodity == name,
                  onTap: () => setState(() => _commodity = name),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            stateNameIn(
              ref.watch(farmerPlaceProvider).stateOrHome,
              ref.watch(selectedLanguageProvider) ??
                  AppLanguage.defaultLanguage,
            ),
            style: text.titleSmall,
          ),
          const SizedBox(height: AppSpacing.sm),
          ...ref
              .watch(livePricesProvider(query))
              .when(
                loading: () => [
                  const Center(child: CircularProgressIndicator()),
                ],
                error: (_, _) => [
                  Text(l10n.livePricesError, style: text.bodyLarge),
                  const SizedBox(height: AppSpacing.md),
                  FilledButton(
                    onPressed: () => ref.invalidate(livePricesProvider(query)),
                    child: Text(l10n.retry),
                  ),
                ],
                data: (prices) => prices.isEmpty
                    ? [Text(l10n.livePricesEmpty, style: text.bodyLarge)]
                    : [
                        for (final price in prices) ...[
                          _PriceCard(price: price),
                          const SizedBox(height: AppSpacing.sm),
                        ],
                      ],
              ),
        ],
      ),
    );
  }
}

class _PriceCard extends StatelessWidget {
  const _PriceCard({required this.price});

  final LivePrice price;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    String money(int? value) => value == null ? '–' : formatRupees(l10n, value);
    String spoken(int? value) =>
        value == null ? '–' : formatRupees(l10n, value, symbol: false);

    Widget cell(String label, int? value) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: text.bodySmall),
          Text(money(value), style: text.titleMedium),
        ],
      ),
    );

    return Semantics(
      container: true,
      label:
          '${price.commodity}, ${price.market}. ${l10n.livePricesMin} ${spoken(price.minPrice)}, '
          '${l10n.livePricesMax} ${spoken(price.maxPrice)}, '
          '${l10n.livePricesModal} ${spoken(price.modalPrice)}',
      child: ExcludeSemantics(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(price.commodity, style: text.titleMedium),
                Text(
                  [
                    price.market,
                    price.district,
                    price.arrivalDate,
                  ].where((part) => part.isNotEmpty).join(' · '),
                  style: text.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    cell(l10n.livePricesMin, price.minPrice),
                    cell(l10n.livePricesModal, price.modalPrice),
                    cell(l10n.livePricesMax, price.maxPrice),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
