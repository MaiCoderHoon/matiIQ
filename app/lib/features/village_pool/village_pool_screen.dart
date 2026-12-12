import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/app_language.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/tokens.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/verdict_card.dart' show CropLabel;
import 'pool_controller.dart';
import 'pool_repository.dart';
import '../../shared/widgets/app_nav_bar.dart';
import '../../shared/widgets/brand_app_bar.dart';
import '../../shared/widgets/title_band.dart';

/// Village Pool: farmers in one village pool small lots of one crop to fill a
/// truck for one buyer. Pools, members and offers are scripted sample data
/// (demo mode).
class VillagePoolScreen extends ConsumerWidget {
  const VillagePoolScreen({super.key});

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
            ? PoolMessage(
                text: l10n.poolsEmptyTitle,
                hint: l10n.poolsEmptyHint,
                icon: Icons.groups_outlined,
              )
            : _PoolList(pools: pools),
      ),
    );
  }
}

class _PoolList extends StatelessWidget {
  const _PoolList({required this.pools});

  final List<Pool> pools;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BandedList.builder(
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
      itemCount: pools.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Text(
            l10n.poolIntro,
            style: Theme.of(context).textTheme.bodyLarge,
          );
        }
        return Padding(
          padding: const EdgeInsets.only(top: AppSpacing.md),
          child: _PoolCard(pool: pools[index - 1]),
        );
      },
    );
  }
}

class _PoolCard extends ConsumerWidget {
  const _PoolCard({required this.pool});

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
      clipBehavior: Clip.antiAlias,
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
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: PoolProgress(
                  pool: pool,
                  title: l10n.poolCardTitle(crop, village),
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
        const SizedBox(height: AppSpacing.sm),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          child: LinearProgressIndicator(
            minHeight: 12,
            value: (pool.totalKg / pool.targetKg).clamp(0.0, 1.0),
            backgroundColor: AppColors.line,
            color: pool.isFull ? AppColors.secondary : AppColors.primary,
          ),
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

/// A centred message for the empty and error states, with an optional hint,
/// icon and action.
class PoolMessage extends StatelessWidget {
  const PoolMessage({
    super.key,
    required this.text,
    this.hint,
    this.icon,
    this.action,
  });

  final String text;
  final String? hint;
  final IconData? icon;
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
            if (icon != null) ...[
              Icon(icon, size: 48, color: AppColors.inkSecondary),
              const SizedBox(height: AppSpacing.md),
            ],
            Text(text, textAlign: TextAlign.center, style: theme.titleMedium),
            if (hint != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(hint!, textAlign: TextAlign.center, style: theme.bodyLarge),
            ],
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
