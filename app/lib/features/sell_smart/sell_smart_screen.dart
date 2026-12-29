import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show NumberFormat;

import '../../core/api/api_client.dart';
import '../../core/app_language.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/tokens.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/verdict_card.dart';
import '../calendar/calendar_controller.dart' show calendarTodayProvider;
import 'mandi_repository.dart';
import 'price_forecast.dart';
import '../../shared/widgets/app_icon.dart';
import '../../shared/widgets/app_nav_bar.dart';
import '../../shared/widgets/brand_app_bar.dart';
import '../../shared/widgets/choice_pill.dart';
import '../../shared/widgets/hero_banner.dart';
import '../../shared/widgets/offline_notice.dart';
import '../../shared/widgets/title_band.dart';

/// The button under the verdict that opens Village Pool for the same crop.
/// Opens today's live mandi prices from the top of Sell Smart.
const sellSmartLivePricesKey = Key('sell-smart-live-prices');

/// Says which day the prices are from, when they are not today's.
const sellPricesDayKey = Key('sell-prices-day');

const sellPoolCropKey = Key('sell-pool-crop');

/// The lot sizes the farmer can pick, in quintals.
const sellLotChoices = [5, 10, 20];

/// The lot shown first: the demo farmer's ten quintals.
const sellDefaultLot = 10;

/// Sell Smart: should the farmer sell or hold, how the price has moved, and
/// which nearby mandi pays the most once the cost of getting there is taken
/// off. Prices are scripted sample data (demo mode).
class SellSmartScreen extends ConsumerStatefulWidget {
  const SellSmartScreen({super.key, this.initialCrop = Crop.paddy});

  /// The crop shown first. The voice chat opens the screen on the crop it
  /// just talked about.
  final Crop initialCrop;

  @override
  ConsumerState<SellSmartScreen> createState() => _SellSmartScreenState();
}

class _SellSmartScreenState extends ConsumerState<SellSmartScreen> {
  late final List<Crop> _crops = ref.read(apiClientProvider) == null
      ? Crop.fieldCrops
      : Crop.liveSellCrops;
  late Crop _crop = _offered(widget.initialCrop);

  Crop _offered(Crop crop) => _crops.contains(crop) ? crop : _crops.first;
  int _days = 7;
  int _quintals = sellDefaultLot;

  @override
  void initState() {
    super.initState();
    // Ask for every crop's prices now (three small lists the provider keeps).
    // Otherwise a tap on another crop requests its prices only during that
    // frame's build, and the card and list blank out for one frame.
    for (final crop in _crops) {
      ref.read(cropMarketProvider(crop));
    }
  }

  @override
  void didUpdateWidget(SellSmartScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // A new link to the same screen (?crop=wheat while paddy is open) is a new
    // request. The same crop again leaves the user's own pick alone.
    if (widget.initialCrop != oldWidget.initialCrop) {
      _crop = _offered(widget.initialCrop);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final language =
        ref.watch(selectedLanguageProvider) ?? AppLanguage.defaultLanguage;
    final market = ref.watch(cropMarketProvider(_crop));

    return Scaffold(
      appBar: const BrandAppBar(),
      bottomNavigationBar: const AppNavBar(current: AppTab.sell),
      body: BandedList(
        band: TitleBand(
          title: l10n.sellSmartTitle,
          subtitle: l10n.sellSmartSubtitle,
        ),
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              key: sellSmartLivePricesKey,
              style: TextButton.styleFrom(
                minimumSize: const Size(
                  AppSizes.tapTarget,
                  AppSizes.primaryControl,
                ),
              ),
              onPressed: () => context.push(AppRoutes.livePrices),
              child: Text(l10n.livePricesTitle),
            ),
          ),
          Semantics(
            header: true,
            child: Text(l10n.cropPickerLabel, style: text.titleSmall),
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final crop in _crops)
                ChoicePill(
                  label: crop.label(l10n),
                  selected: crop == _crop,
                  onTap: () => setState(() => _crop = crop),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Semantics(
            header: true,
            child: Text(l10n.netLotLabel, style: text.titleSmall),
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final quintals in sellLotChoices)
                ChoicePill(
                  key: Key('sell-lot-$quintals'),
                  label: l10n.netLotQuintals(quintals),
                  selected: quintals == _quintals,
                  onTap: () => setState(() => _quintals = quintals),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          market.when(
            loading: () => const _DelayedLoading(),
            error: (_, _) => _ErrorView(
              onRetry: () => ref.invalidate(cropMarketProvider(_crop)),
            ),
            data: (data) => _buildMarket(l10n, language, data),
          ),
        ],
      ),
    );
  }

  Widget _buildMarket(
    AppLocalizations l10n,
    AppLanguage language,
    CropMarket market,
  ) {
    final text = Theme.of(context).textTheme;
    if (market.history.isEmpty &&
        market.quotes.isEmpty &&
        market.procurement == null) {
      return _EmptyView(crop: market.crop);
    }

    final advice = adviseSale(market);
    final verdict = advice.verdict;
    final mandiName = market.referenceMandi.name(language);

    final best = advice.options.firstOrNull;
    final oldDay = market.olderThan(ref.watch(calendarTodayProvider));
    final day = oldDay == null ? null : formatPriceDay(l10n, oldDay);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (market.cachedAt case final savedAt?) ...[
          OfflineNotice(savedAt: savedAt),
          const SizedBox(height: AppSpacing.md),
        ],
        if (day != null) ...[
          Text(
            l10n.pricesFromDay(day),
            key: sellPricesDayKey,
            style: text.titleSmall,
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        if (best != null) ...[
          HeroBanner(
            icon: const AppIcon(AppIcons.sellSmart),
            title: l10n.sellBestNetTitle,
            amount: formatRupees(l10n, best.netPrice),
            // A farmer sells to the government through the village's own
            // society, so it may come with no distance.
            caption: best.mandi.isProcurement && best.mandi.distanceKm == 0
                ? l10n.sellBestMspNearCaption
                : best.mandi.isProcurement
                ? l10n.sellBestMspCaption(best.mandi.distanceKm)
                : l10n.sellBestNetCaption(
                    best.mandi.name(language),
                    best.mandi.distanceKm,
                  ),
            semanticsLabel:
                best.mandi.isProcurement && best.mandi.distanceKm == 0
                ? l10n.sellBestMspNearSemantics(
                    formatRupees(l10n, best.netPrice, symbol: false),
                  )
                : best.mandi.isProcurement
                ? l10n.sellBestMspSemantics(
                    formatRupees(l10n, best.netPrice, symbol: false),
                    best.mandi.distanceKm,
                  )
                : l10n.sellBestNetSemantics(
                    formatRupees(l10n, best.netPrice, symbol: false),
                    best.mandi.name(language),
                    best.mandi.distanceKm,
                  ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.netLotTotal(
              _quintals,
              formatRupees(l10n, best.netForQuintals(_quintals)),
            ),
            style: text.titleMedium,
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
        if (verdict != null) ...[
          VerdictCard(
            crop: market.crop,
            price: market.history.last,
            mandiName: mandiName,
            verdict: verdict,
          ),
          if (advice.forecast case final forecast?) ...[
            const SizedBox(height: AppSpacing.md),
            _ForecastCard(
              forecast: forecast,
              // The verdict is the rule tested on real prices. The rough
              // forecast's advice shows only when it says the same.
              wait:
                  (advice.wait == WaitAdvice.wait) ==
                      (verdict.action == VerdictAction.hold)
                  ? advice.wait ?? WaitAdvice.sellNow
                  : null,
            ),
          ],
          if (Crop.fieldCrops.contains(market.crop)) ...[
            const SizedBox(height: AppSpacing.md),
            OutlinedButton.icon(
              key: sellPoolCropKey,
              onPressed: () =>
                  context.push(AppRoutes.villagePoolFor(market.crop)),
              icon: const AppIcon(AppIcons.villagePool),
              label: Text(l10n.sellPoolCrop),
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          _ChartCard(
            children: [
              Semantics(
                header: true,
                child: Text(l10n.chartTitle, style: text.titleLarge),
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  for (final (days, label) in [
                    (7, l10n.chartRange7),
                    (30, l10n.chartRange30),
                  ])
                    ChoicePill(
                      label: label,
                      selected: days == _days,
                      minHeight: AppSizes.tapTarget,
                      onTap: () => setState(() => _days = days),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              _PriceChange(prices: _window(market.history, _days)),
              const SizedBox(height: AppSpacing.md),
              _PriceChart(
                prices: _window(market.history, _days),
                lastDay: day,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(l10n.chartCaption(mandiName), style: text.bodySmall),
            ],
          ),
        ] else if (market.history.isNotEmpty)
          Text(l10n.trendUnavailable, style: text.bodyLarge),
        if (advice.options.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.lg),
          Semantics(
            header: true,
            child: Text(l10n.mandiListTitle, style: text.titleLarge),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(l10n.mandiListHint, style: text.bodySmall),
          // The server's distances and rates per kilometre are not surveyed.
          if (ref.watch(apiClientProvider) != null &&
              market.quotes.isNotEmpty)
            Text(l10n.transportEstimateNote, style: text.bodySmall),
          const SizedBox(height: AppSpacing.md),
          for (var i = 0; i < advice.options.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: _MandiRow(
                rank: i + 1,
                quote: advice.options[i],
                language: language,
              ),
            ),
        ],
      ],
    );
  }

  /// The last [days] days plus today: `days + 1` points, or all there are.
  static List<int> _window(List<int> history, int days) => history.length > days
      ? history.sublist(history.length - 1 - days)
      : history;
}

/// One way to sell in the ranked list, a mandi or the procurement centre: rank, name, net price, and how it was worked
/// out. The first row also says it is the best, in words.
class _MandiRow extends StatelessWidget {
  const _MandiRow({
    required this.rank,
    required this.quote,
    required this.language,
  });

  final int rank;
  final MandiQuote quote;
  final AppLanguage language;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final procurement = quote.mandi.isProcurement;
    final name = procurement ? l10n.mspOptionName : quote.mandi.name(language);
    final netPlain = formatRupees(l10n, quote.netPrice, symbol: false);

    return Semantics(
      container: true,
      label: procurement && quote.mandi.distanceKm == 0
          ? l10n.mspNearRowSummary(rank, netPlain)
          : procurement
          ? l10n.mspRowSummary(rank, netPlain, quote.mandi.distanceKm)
          : l10n.mandiRowSummary(rank, name, netPlain, quote.mandi.distanceKm),
      child: ExcludeSemantics(
        child: Material(
          // The best mandi sits on sage with a green edge; the tick and words
          // below still say it, so colour is never the only signal.
          color: rank == 1 ? AppColors.sageSoft : AppColors.surface,
          elevation: rank == 1 ? AppElevation.none : AppElevation.low,
          shadowColor: AppColors.shadow,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.card),
            side: rank == 1
                ? const BorderSide(color: AppColors.primary, width: 1.5)
                : BorderSide.none,
          ),
          // Rank beside a column, never name and price side by side: at 200%
          // text on a small phone there is no room for both on one line.
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  constraints: const BoxConstraints(
                    minWidth: AppSizes.tapTarget - AppSpacing.sm,
                    minHeight: AppSizes.tapTarget - AppSpacing.sm,
                  ),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: rank == 1 ? AppColors.primary : AppColors.line,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '$rank',
                    style: text.labelLarge?.copyWith(
                      color: rank == 1 ? AppColors.onPrimary : AppColors.ink,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: text.titleMedium),
                      Text(
                        formatRupees(l10n, quote.netPrice),
                        style: text.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (rank == 1) ...[
                        const SizedBox(height: AppSpacing.xs),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.check_circle,
                              size: 20,
                              color: AppColors.primary,
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Flexible(
                              child: Text(
                                l10n.mandiBestBadge,
                                style: text.labelLarge?.copyWith(
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: AppSpacing.sm),
                      _Breakdown(quote: quote),
                      if (procurement) ...[
                        const SizedBox(height: AppSpacing.xs),
                        Text(l10n.mspNote, style: text.bodySmall),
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

/// The price a week ahead: the expected price, the range it is likely to
/// stay in, and whether to sell now or wait. The advice is in words, so it
/// does not rest on a colour.
class _ForecastCard extends StatelessWidget {
  const _ForecastCard({required this.forecast, required this.wait});

  final PriceForecast forecast;
  /// Null when the forecast's advice would contradict the verdict.
  final WaitAdvice? wait;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final waiting = wait == WaitAdvice.wait;
    final advice = switch (wait) {
      WaitAdvice.wait => l10n.forecastWait,
      WaitAdvice.sellNow => l10n.forecastSellNow,
      null => '',
    };

    return Semantics(
      container: true,
      label: l10n.forecastSemantics(
        forecast.horizonDays,
        formatRupees(l10n, forecast.expected, symbol: false),
        formatRupees(l10n, forecast.low, symbol: false),
        formatRupees(l10n, forecast.high, symbol: false),
        advice,
      ),
      child: ExcludeSemantics(
        child: _ChartCard(
          children: [
            Text(
              l10n.forecastTitle(forecast.horizonDays),
              style: text.titleLarge,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.forecastExpected(formatRupees(l10n, forecast.expected)),
              style: text.headlineSmall,
            ),
            Text(
              l10n.forecastRange(
                formatRupees(l10n, forecast.low),
                formatRupees(l10n, forecast.high),
              ),
              style: text.bodyLarge,
            ),
            if (wait != null) ...[
              const SizedBox(height: AppSpacing.md),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    waiting ? Icons.hourglass_bottom : Icons.check_circle,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      advice,
                      style: text.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: AppSpacing.sm),
            Text(l10n.forecastNote, style: text.bodySmall),
          ],
        ),
      ),
    );
  }
}

/// How a take-home price was worked out, one line per cost, in rupees per
/// quintal. Storage and fees show only when there is something to pay.
class _Breakdown extends StatelessWidget {
  const _Breakdown({required this.quote});

  final MandiQuote quote;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;

    Widget line(String label, String value, {bool bold = false}) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            label,
            style: bold
                ? text.bodyMedium?.copyWith(fontWeight: FontWeight.w800)
                : text.bodySmall,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Text(
          value,
          style: bold
              ? text.bodyMedium?.copyWith(fontWeight: FontWeight.w800)
              : text.bodySmall,
        ),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.netPerQuintal, style: text.labelMedium),
        const SizedBox(height: AppSpacing.xs),
        line(l10n.netRowPrice, formatRupees(l10n, quote.price)),
        if (quote.mandi.distanceKm > 0)
          line(
            l10n.netRowTransport(quote.mandi.distanceKm),
            '- ${formatRupees(l10n, quote.transportCost)}',
          ),
        if (quote.storageCost > 0)
          line(
            l10n.netRowStorage,
            '- ${formatRupees(l10n, quote.storageCost)}',
          ),
        if (quote.fees > 0)
          line(l10n.netRowFees, '- ${formatRupees(l10n, quote.fees)}'),
        const Divider(height: AppSpacing.md),
        line(l10n.netRowNet, formatRupees(l10n, quote.netPrice), bold: true),
      ],
    );
  }
}

/// A line chart of daily prices. Drawn by hand so the screen needs no chart
/// package; the min and max sit beside it as text so they scale with the
/// user's text size.
/// The price trend's panel: white with a sage edge and round corners.
class _ChartCard extends StatelessWidget {
  const _ChartCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.hero),
        border: Border.all(color: AppColors.sage, width: 1.5),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
    );
  }
}

/// How the price moved over the chart's range, in words with an arrow:
/// "Up ₹54 (2.7%) in 30 days". The arrow and colour repeat what the words
/// say, so neither is needed to read it.
class _PriceChange extends StatelessWidget {
  const _PriceChange({required this.prices});

  final List<int> prices;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final days = prices.length - 1;
    final change = prices.last - prices.first;
    final percent = prices.first == 0
        ? ''
        : (NumberFormat.decimalPattern(l10n.localeName)
                ..minimumFractionDigits = 0
                ..maximumFractionDigits = 1)
              .format(change.abs() * 100 / prices.first);
    final amount = formatRupees(l10n, change.abs());
    final (icon, color, label) = change > 0
        ? (
            Icons.trending_up,
            AppColors.primary,
            l10n.chartChangeUp(amount, percent, days),
          )
        : change < 0
        ? (
            Icons.trending_down,
            AppColors.alert,
            l10n.chartChangeDown(amount, percent, days),
          )
        : (
            Icons.trending_flat,
            AppColors.inkSecondary,
            l10n.chartChangeFlat(days),
          );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(child: Icon(icon, color: color)),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            label,
            style: text.bodyLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

class _PriceChart extends StatelessWidget {
  const _PriceChart({required this.prices, this.lastDay});

  final List<int> prices;

  /// The day of the last price, when it is not today.
  final String? lastDay;

  static const _height = 160.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final low = prices.reduce(math.min);
    final high = prices.reduce(math.max);
    final days = prices.length - 1;

    return Semantics(
      image: true,
      container: true,
      label: l10n.chartSemantics(
        days,
        formatRupees(l10n, prices.first, symbol: false),
        formatRupees(l10n, prices.last, symbol: false),
      ),
      child: ExcludeSemantics(
        child: Column(
          children: [
            SizedBox(
              height: _height,
              child: Row(
                children: [
                  Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(formatRupees(l10n, high), style: text.bodySmall),
                      Text(formatRupees(l10n, low), style: text.bodySmall),
                    ],
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: CustomPaint(
                      size: Size.infinite,
                      painter: _ChartPainter(prices),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(l10n.chartStart(days), style: text.bodySmall),
                ),
                const SizedBox(width: AppSpacing.sm),
                Flexible(
                  child: Text(
                    lastDay ?? l10n.chartToday,
                    textAlign: TextAlign.end,
                    style: text.bodySmall,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ChartPainter extends CustomPainter {
  const _ChartPainter(this.prices);

  final List<int> prices;

  static const _inset = 8.0;

  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = AppColors.line
      ..strokeWidth = 1;
    for (final fraction in const [0.0, 0.5, 1.0]) {
      final y = _inset + (size.height - 2 * _inset) * fraction;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    if (prices.isEmpty) return;

    final low = prices.reduce(math.min);
    final high = prices.reduce(math.max);
    final span = (high - low).toDouble();
    final usableHeight = size.height - 2 * _inset;
    final usableWidth = size.width - 2 * _inset;

    Offset point(int index) {
      final x = prices.length == 1
          ? size.width / 2
          : _inset + usableWidth * index / (prices.length - 1);
      // A flat series sits on the middle line.
      final y = span == 0
          ? size.height / 2
          : _inset + usableHeight * (1 - (prices[index] - low) / span);
      return Offset(x, y);
    }

    final path = Path()..moveTo(point(0).dx, point(0).dy);
    for (var i = 1; i < prices.length; i++) {
      final p = point(i);
      path.lineTo(p.dx, p.dy);
    }
    // A soft green wash under the line, fading to nothing at the bottom.
    final area = Path.from(path)
      ..lineTo(point(prices.length - 1).dx, size.height)
      ..lineTo(point(0).dx, size.height)
      ..close();
    canvas.drawPath(
      area,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.primary.withValues(alpha: 0.22),
            AppColors.primary.withValues(alpha: 0),
          ],
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = AppColors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );

    // Today: a dot with a ring so it stands out from the line.
    final today = point(prices.length - 1);
    canvas.drawCircle(today, 8, Paint()..color = AppColors.surface);
    canvas.drawCircle(today, 5, Paint()..color = AppColors.primary);
  }

  @override
  bool shouldRepaint(_ChartPainter old) => !listEquals(old.prices, prices);
}

/// Shows a spinner only if loading takes longer than 300 ms (design decision
/// 2A). The data is local, so usually nothing flashes at all.
class _DelayedLoading extends StatefulWidget {
  const _DelayedLoading();

  @override
  State<_DelayedLoading> createState() => _DelayedLoadingState();
}

class _DelayedLoadingState extends State<_DelayedLoading> {
  Timer? _timer;
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 300), () {
      if (mounted) setState(() => _visible = true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_visible) return const SizedBox.shrink();
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.lg),
        child: CircularProgressIndicator(),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.sellSmartError, style: Theme.of(context).textTheme.bodyLarge),
        const SizedBox(height: AppSpacing.md),
        FilledButton(onPressed: onRetry, child: Text(l10n.retry)),
      ],
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView({required this.crop});

  final Crop crop;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.noPriceYet(crop.label(l10n)), style: text.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        Text(l10n.pickAnotherCrop, style: text.bodyLarge),
      ],
    );
  }
}
