import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show FilteringTextInputFormatter;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/api/api_client.dart';
import '../../core/app_language.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/tokens.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/app_icon.dart';
import '../../shared/widgets/choice_pill.dart';
import '../../shared/widgets/offline_notice.dart';
import '../../shared/widgets/verdict_card.dart' show CropLabel, formatRupees;
import '../sell_smart/mandi_repository.dart' show Crop;
import '../welcome/welcome_scenes.dart';
import 'pool_controller.dart';
import 'pool_repository.dart';
import '../../shared/widgets/app_nav_bar.dart';
import '../../shared/widgets/brand_app_bar.dart';
import '../../shared/widgets/title_band.dart';
import '../../shared/widgets/tractor_progress.dart';

/// Village Pool: farmers in one village pool small lots of one crop to fill a
/// truck for one buyer. In demo mode the pools, members and offers are
/// scripted sample data.
class VillagePoolScreen extends ConsumerWidget {
  const VillagePoolScreen({super.key, this.initialCrop});

  /// The crop a link asked for, if any.
  final Crop? initialCrop;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final pools = ref.watch(poolsProvider);

    return Scaffold(
      appBar: const BrandAppBar(),
      bottomNavigationBar: const AppNavBar(current: AppTab.village),
      body: pools.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => PoolMessage(
          text: l10n.poolsError,
          action: FilledButton(
            onPressed: () => ref.invalidate(poolsProvider),
            child: Text(l10n.retry),
          ),
        ),
        data: (pools) => pools.isEmpty
            ? const _NoPools()
            : _PoolList(pools: pools, initialCrop: initialCrop),
      ),
    );
  }
}

/// Keys for the Village Pool controls that tests and the voice flow tap.
abstract final class PoolKeys {
  static const mineTab = Key('pool-tab-mine');
  static const nearbyTab = Key('pool-tab-nearby');
  static const create = Key('pool-create');
  static const createStart = Key('pool-create-start');
  static const createQuantity = Key('pool-create-quantity');
}

enum _PoolTab { mine, nearby }

/// No pool anywhere yet: a tractor still on its way through the village, and
/// the button that starts the first pool.
class _NoPools extends StatelessWidget {
  const _NoPools();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return BandedList(
      band: TitleBand(
        title: l10n.poolTitle,
        subtitle: l10n.poolSubtitle,
        art: BandArt.village,
      ),
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md + MediaQuery.paddingOf(context).bottom,
      ),
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.hero),
          child: const SizedBox(
            height: 200,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [AppSkyColors.poolTop, AppSkyColors.poolLow],
                ),
              ),
              child: WelcomeSceneView(scene: WelcomeScene.pool, delta: 0),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          l10n.poolsEmptyTitle,
          textAlign: TextAlign.center,
          style: text.titleLarge,
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          l10n.poolsEmptyHint,
          textAlign: TextAlign.center,
          style: text.bodyLarge,
        ),
        const SizedBox(height: AppSpacing.lg),
        // With no pool at all, starting one is the way forward.
        FilledButton.icon(
          key: PoolKeys.create,
          onPressed: () => _showCreateSheet(context, Crop.fieldCrops),
          icon: const Icon(Icons.add),
          label: Text(l10n.poolCreate),
        ),
      ],
    );
  }
}

class _PoolList extends ConsumerStatefulWidget {
  const _PoolList({required this.pools, this.initialCrop});

  final List<Pool> pools;
  final Crop? initialCrop;

  @override
  ConsumerState<_PoolList> createState() => _PoolListState();
}

class _PoolListState extends ConsumerState<_PoolList> {
  _PoolTab _tab = _PoolTab.mine;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final asked = widget.initialCrop;
    // The crop a link asked for goes first; the sort is stable, so the rest
    // keep their order.
    final local = widget.pools.where((p) => p.isLocal).toList()
      ..sort((a, b) => (b.crop == asked ? 1 : 0) - (a.crop == asked ? 1 : 0));
    final nearby = widget.pools.where((p) => !p.isLocal).toList()
      ..sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
    // A crop can get a new pool only when the village has no open one for it.
    final openCrops = {
      for (final pool in local)
        if (!pool.isFull) pool.crop,
    };
    final newCrops = Crop.fieldCrops
        .where((c) => !openCrops.contains(c))
        .toList();

    Widget gap(Widget child) => Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: child,
    );

    return BandedList(
      band: TitleBand(
        title: l10n.poolTitle,
        subtitle: l10n.poolSubtitle,
        art: BandArt.village,
      ),
      // The list sets its own padding, so it adds the navigation bar's height
      // itself, or the last card ends up under the bar.
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md + MediaQuery.paddingOf(context).bottom,
      ),
      children: [
        if (ref.watch(poolsSavedAtProvider) case final savedAt?) ...[
          OfflineNotice(savedAt: savedAt),
          const SizedBox(height: AppSpacing.md),
        ],
        Text(l10n.poolIntro, style: text.bodyLarge),
        const SizedBox(height: AppSpacing.md),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            ChoicePill(
              key: PoolKeys.mineTab,
              label: l10n.poolTabMine,
              selected: _tab == _PoolTab.mine,
              onTap: () => setState(() => _tab = _PoolTab.mine),
            ),
            ChoicePill(
              key: PoolKeys.nearbyTab,
              label: l10n.poolTabNearby,
              selected: _tab == _PoolTab.nearby,
              onTap: () => setState(() => _tab = _PoolTab.nearby),
            ),
          ],
        ),
        if (_tab == _PoolTab.mine) ...[
          if (local.isEmpty)
            gap(Text(l10n.poolMineEmpty, style: text.bodyLarge)),
          for (final pool in local) gap(_HeroPoolCard(pool: pool)),
          if (newCrops.isNotEmpty)
            gap(
              OutlinedButton.icon(
                key: PoolKeys.create,
                onPressed: () => _showCreateSheet(context, newCrops, asked),
                icon: const Icon(Icons.add),
                label: Text(l10n.poolCreate),
              ),
            ),
        ] else ...[
          if (nearby.isEmpty)
            gap(Text(l10n.poolNearbyEmpty, style: text.bodyLarge)),
          for (final pool in nearby) gap(_PoolCard(pool: pool)),
        ],
        if (switch (ref.watch(dataSourceProvider).valueOrNull) {
              DataSource.scripted => l10n.poolDemoNote,
              DataSource.sampleServer => l10n.serverSampleNote,
              _ => null,
            }
            case final note?)
          gap(Text(note, style: text.bodySmall)),
      ],
    );
  }
}

/// The sheet that starts a pool in the farmer's village with their own lot.
Future<void> _showCreateSheet(
  BuildContext context,
  List<Crop> crops, [
  Crop? preferred,
]) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => _CreateSheet(crops: crops, preferred: preferred),
  );
}

class _CreateSheet extends ConsumerStatefulWidget {
  const _CreateSheet({required this.crops, this.preferred});

  final List<Crop> crops;

  /// The crop to start on, when it is one of [crops].
  final Crop? preferred;

  @override
  ConsumerState<_CreateSheet> createState() => _CreateSheetState();
}

class _CreateSheetState extends ConsumerState<_CreateSheet> {
  late Crop _crop = widget.crops.contains(widget.preferred)
      ? widget.preferred!
      : widget.crops.first;
  late final TextEditingController _quantity = TextEditingController(
    text: '${ref.read(farmerLotKgProvider)}',
  );
  bool _creating = false;
  bool _quantityInvalid = false;

  @override
  void dispose() {
    _quantity.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    // A whole number of kilograms from 1 to what one truck holds.
    final kg = int.tryParse(_quantity.text.trim());
    if (kg == null || kg < 1 || kg > maxNewLotKg) {
      setState(() => _quantityInvalid = true);
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final l10n = AppLocalizations.of(context);
    setState(() => _creating = true);
    final pool = await ref
        .read(poolsProvider.notifier)
        .create(_crop, quantityKg: kg);
    if (mounted) navigator.pop();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          pool == null
              ? l10n.poolCreateFailed
              : l10n.poolCreatedSnack(pool.crop.label(l10n)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return SafeArea(
      child: SingleChildScrollView(
        // The keyboard covers the bottom of a sheet unless it is added here.
        padding: EdgeInsets.fromLTRB(
          AppSpacing.md,
          0,
          AppSpacing.md,
          AppSpacing.lg + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.poolCreateTitle, style: text.titleLarge),
            const SizedBox(height: AppSpacing.sm),
            Text(l10n.poolCreateHint, style: text.bodyLarge),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final crop in widget.crops)
                  ChoicePill(
                    label: crop.label(l10n),
                    selected: crop == _crop,
                    onTap: () => setState(() => _crop = crop),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              key: PoolKeys.createQuantity,
              controller: _quantity,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              textInputAction: TextInputAction.done,
              style: text.bodyLarge,
              onChanged: (_) {
                if (_quantityInvalid) setState(() => _quantityInvalid = false);
              },
              onSubmitted: (_) => _creating ? null : _create(),
              decoration: InputDecoration(
                labelText: l10n.poolCreateQuantityLabel,
                suffixText: l10n.poolKgUnit,
                errorText: _quantityInvalid
                    ? l10n.poolCreateQuantityError(maxNewLotKg)
                    : null,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            FilledButton(
              key: PoolKeys.createStart,
              onPressed: _creating ? null : _create,
              child: Text(l10n.poolCreateStart),
            ),
          ],
        ),
      ),
    );
  }
}

/// A pool in the farmer's own village: a large sage card with how full the
/// truck is, who is in it, what the truck should fetch and the join button.
class _HeroPoolCard extends ConsumerWidget {
  const _HeroPoolCard({required this.pool});

  final Pool pool;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final language =
        ref.watch(selectedLanguageProvider) ?? AppLanguage.defaultLanguage;
    final crop = pool.crop.label(l10n);
    final village = pool.villageName(language);
    void open() => context.push(AppRoutes.poolDetail(pool.id));

    return Card(
      color: AppColors.sage,
      elevation: AppElevation.none,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.hero),
        side: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              button: true,
              excludeSemantics: true,
              label: l10n.poolSummarySemantics(
                crop,
                village,
                pool.percentFilled,
                pool.totalKg,
                pool.targetKg,
              ),
              onTap: open,
              child: InkWell(
                onTap: open,
                borderRadius: BorderRadius.circular(AppRadius.card),
                child: PoolProgress(
                  pool: pool,
                  title: l10n.poolCardTitle(crop, village),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            PoolMembersStrip(pool: pool),
            const SizedBox(height: AppSpacing.sm),
            PoolFacts(pool: pool),
            const SizedBox(height: AppSpacing.md),
            PoolJoinButton(pool: pool),
            const SizedBox(height: AppSpacing.xs),
            TextButton(onPressed: open, child: Text(l10n.poolViewDetails)),
          ],
        ),
      ),
    );
  }
}

/// The first few farmers in a pool as initials in circles, then how many
/// there are in words. The circles are decoration: the count is what a
/// screen reader says.
class PoolMembersStrip extends ConsumerWidget {
  const PoolMembersStrip({super.key, required this.pool});

  final Pool pool;

  static const _shown = 5;
  static const _fills = [
    AppArtColors.hillNear,
    AppArtColors.wall,
    AppArtColors.fieldFar,
    AppColors.sageSoft,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final language =
        ref.watch(selectedLanguageProvider) ?? AppLanguage.defaultLanguage;
    final members = pool.members;

    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        ExcludeSemantics(
          child: Wrap(
            spacing: AppSpacing.xs,
            children: [
              for (final (i, member) in members.take(_shown).indexed)
                CircleAvatar(
                  radius: 20,
                  backgroundColor: member.isYou
                      ? AppColors.primary
                      : _fills[i % _fills.length],
                  child: member.isYou
                      ? const Icon(Icons.person, color: AppColors.onPrimary)
                      : Text(
                          memberInitials(member.name(language)),
                          style: text.labelLarge?.copyWith(
                            color: AppColors.ink,
                          ),
                          textScaler: TextScaler.noScaling,
                        ),
                ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        Text(l10n.poolFarmerCount(members.length), style: text.bodyLarge),
      ],
    );
  }
}

/// The first letter of a name's first and last words: "RS" for Ramesh Sahu.
/// Works on whole characters, so a Hindi letter keeps its vowel sign.
String memberInitials(String name) {
  final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
  if (words.isEmpty) return '';
  final first = words.first.characters.first;
  if (words.length == 1) return first;
  return first + words.last.characters.first;
}

/// What the whole truck should fetch, how much more that is than the mandi,
/// and how many buyers are interested. A line is left out when its number is
/// not known yet.
class PoolFacts extends StatelessWidget {
  const PoolFacts({super.key, required this.pool});

  final Pool pool;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final sale = pool.expectedSaleRupees;
    final extra = pool.extraPaisePerKg;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (sale != null)
          _FactRow(
            icon: const AppIcon(AppIcons.sellSmart),
            label: l10n.poolExpectedSale,
            value: formatRupees(l10n, sale),
          ),
        if (extra != null)
          _FactRow(
            icon: const AppIcon(AppIcons.mandiPrices),
            label: l10n.poolBetterPrice,
            value: l10n.poolBetterPriceValue(formatOfferPerKg(l10n, extra)),
          ),
        if (pool.buyerCount > 0)
          _FactRow(
            icon: const AppIcon(AppIcons.buyers),
            label: l10n.poolBuyers,
            value: l10n.poolBuyerCount(pool.buyerCount),
          ),
      ],
    );
  }
}

class _FactRow extends StatelessWidget {
  const _FactRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final Widget icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IconTheme(
              data: const IconThemeData(color: AppColors.primary, size: 28),
              child: icon,
            ),
            const SizedBox(width: AppSpacing.sm),
            // Label above value: at 200% text the two do not fit side by side.
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: text.bodySmall?.copyWith(
                      color: AppColors.inkSecondary,
                    ),
                  ),
                  Text(
                    value,
                    style: text.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A pool in a nearby village: progress, the offer and how far away it is.
class _PoolCard extends ConsumerWidget {
  const _PoolCard({required this.pool});

  final Pool pool;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final language =
        ref.watch(selectedLanguageProvider) ?? AppLanguage.defaultLanguage;
    final crop = pool.crop.label(l10n);
    final village = pool.villageName(language);
    void open() => context.push(AppRoutes.poolDetail(pool.id));

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            button: true,
            excludeSemantics: true,
            label: [
              l10n.poolSummarySemantics(
                crop,
                village,
                pool.percentFilled,
                pool.totalKg,
                pool.targetKg,
              ),
              l10n.poolDistance(pool.distanceKm),
            ].join(', '),
            onTap: open,
            child: InkWell(
              onTap: open,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    PoolProgress(
                      pool: pool,
                      title: l10n.poolCardTitle(crop, village),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      children: [
                        const AppIcon(
                          AppIcons.location,
                          size: 20,
                          color: AppColors.inkSecondary,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Flexible(
                          child: Text(
                            l10n.poolDistance(pool.distanceKm),
                            style: text.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              0,
              AppSpacing.md,
              AppSpacing.md,
            ),
            child: PoolJoinButton(pool: pool),
          ),
        ],
      ),
    );
  }
}

/// A pool's title, how full its truck is and the buyer's offer. Shared by the
/// list card and the detail screen.
class PoolProgress extends StatelessWidget {
  const PoolProgress({
    super.key,
    required this.pool,
    required this.title,
    this.showOffer = true,
  });

  final Pool pool;
  final String title;

  /// False on the detail screen, which shows the offer in its own section.
  final bool showOffer;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final offer = pool.offerPaisePerKg;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: text.titleMedium),
        if (pool.villageUnverified)
          Text(l10n.villageNotVerified, style: text.bodySmall),
        const SizedBox(height: AppSpacing.sm),
        TractorProgress(
          value: (pool.totalKg / pool.targetKg).clamp(0.0, 1.0),
          color: pool.isFull ? AppColors.secondary : AppColors.primary,
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.md,
          children: [
            Text(
              l10n.poolProgress(pool.totalKg, pool.targetKg),
              style: text.bodyLarge,
            ),
            Text(
              l10n.poolPercentFull(pool.percentFilled),
              style: text.bodyLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
          ],
        ),
        if (showOffer) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            offer == null
                ? l10n.poolNoOffer
                : l10n.poolOfferPerKg(formatOfferPerKg(l10n, offer)),
            style: text.bodySmall,
          ),
        ],
      ],
    );
  }
}

/// The buyer's offer as rupees per kilogram: `₹21.50`, or `₹20` when the
/// paise are zero. [offerPaisePerKg] is whole paise.
String formatOfferPerKg(AppLocalizations l10n, int offerPaisePerKg) =>
    NumberFormat.currency(
      locale: l10n.localeName,
      symbol: '₹',
      decimalDigits: offerPaisePerKg % 100 == 0 ? 0 : 2,
    ).format(offerPaisePerKg / 100);

/// "Join pool", or a disabled "Joined" / "Pool full" saying why it cannot be
/// pressed. The label changes, so the state never relies on colour alone.
class PoolJoinButton extends ConsumerStatefulWidget {
  const PoolJoinButton({super.key, required this.pool});

  final Pool pool;

  @override
  ConsumerState<PoolJoinButton> createState() => _PoolJoinButtonState();
}

class _PoolJoinButtonState extends ConsumerState<PoolJoinButton> {
  bool _joining = false;

  Future<void> _join() async {
    // Captured before the await: the join may finish after this screen is
    // gone, and the message should still show.
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    setState(() => _joining = true);
    final JoinResult result;
    try {
      result = await ref.read(poolsProvider.notifier).join(widget.pool.id);
    } finally {
      if (mounted) setState(() => _joining = false);
    }
    messenger.showSnackBar(
      SnackBar(
        content: Text(switch (result.failure) {
          null => l10n.poolJoinedSnack(result.addedKg!),
          PoolJoinFailure.full => l10n.poolJoinFull,
          PoolJoinFailure.alreadyJoined => l10n.poolJoinAlready,
          PoolJoinFailure.notFound ||
          PoolJoinFailure.invalidQuantity ||
          PoolJoinFailure.unavailable => l10n.poolJoinFailed,
        }),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final pool = widget.pool;
    if (pool.hasJoined) {
      return FilledButton.icon(
        onPressed: null,
        icon: const Icon(Icons.check_circle),
        label: Text(l10n.poolJoinedLabel),
      );
    }
    if (pool.isFull) {
      return FilledButton.icon(
        onPressed: null,
        icon: const Icon(Icons.local_shipping),
        label: Text(l10n.poolFullLabel),
      );
    }
    return FilledButton(
      onPressed: _joining ? null : _join,
      child: Text(l10n.poolJoin),
    );
  }
}

/// A centred message when there is nothing to show, with an optional action.
class PoolMessage extends StatelessWidget {
  const PoolMessage({super.key, required this.text, this.action});

  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(text, textAlign: TextAlign.center, style: theme.titleMedium),
            if (action != null) ...[
              const SizedBox(height: AppSpacing.lg),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}
