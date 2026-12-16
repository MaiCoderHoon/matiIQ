import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_language.dart';
import '../../core/theme/tokens.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/verdict_card.dart' show CropLabel, formatRupees;
import 'pool_controller.dart';
import 'pool_repository.dart';
import 'village_pool_screen.dart';
import '../../shared/widgets/brand_app_bar.dart';
import '../../shared/widgets/title_band.dart';

/// One pool: how full the truck is, the buyer's offer and who is in it, with
/// each farmer's share of the offer.
class PoolDetailScreen extends ConsumerWidget {
  const PoolDetailScreen({super.key, required this.poolId});

  final String poolId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final pools = ref.watch(poolsProvider);

    return Scaffold(
      appBar: const BrandAppBar(),
      body: pools.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => PoolMessage(
          text: l10n.poolsError,
          action: FilledButton(
            onPressed: () => ref.invalidate(poolsProvider),
            child: Text(l10n.retry),
          ),
        ),
        data: (pools) {
          final pool = pools.where((p) => p.id == poolId).firstOrNull;
          return pool == null
              ? PoolMessage(text: l10n.poolNotFound)
              : _PoolDetail(pool: pool);
        },
      ),
    );
  }
}

class _PoolDetail extends ConsumerWidget {
  const _PoolDetail({required this.pool});

  final Pool pool;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final language =
        ref.watch(selectedLanguageProvider) ?? AppLanguage.defaultLanguage;
    final offer = pool.offerPaisePerKg;
    final savings = poolSavings(pool);

    return BandedList(
      band: TitleBand(title: l10n.poolDetailTitle, art: BandArt.village),
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md + MediaQuery.paddingOf(context).bottom,
      ),
      children: [
        PoolProgress(
          pool: pool,
          showOffer: false,
          title: l10n.poolCardTitle(
            pool.crop.label(l10n),
            pool.villageName(language),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          pool.isFull
              ? l10n.poolTruckFull
              : l10n.poolRemaining(pool.remainingKg),
          style: text.bodyLarge,
        ),
        const SizedBox(height: AppSpacing.md),
        PoolJoinButton(pool: pool),
        const SizedBox(height: AppSpacing.lg),
        if (offer == null) ...[
          Text(l10n.poolNoOffer, style: text.titleMedium),
          Text(l10n.poolNoOfferHint, style: text.bodySmall),
        ] else
          Text(
            l10n.poolOfferPerKg(formatOfferPerKg(l10n, offer)),
            style: text.titleMedium,
          ),
        const SizedBox(height: AppSpacing.sm),
        PoolFacts(pool: pool),
        if (savings != null) ...[
          const SizedBox(height: AppSpacing.md),
          _SavingsCard(savings: savings),
        ],
        const SizedBox(height: AppSpacing.lg),
        Text(l10n.poolMembersHeading, style: text.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        for (final member in pool.members) ...[
          _MemberRow(
            member: member,
            name: member.isYou ? l10n.poolMemberYou : member.name(language),
            share: pool.shareRupees(member),
            truck: savings?.shareOf(member),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
      ],
    );
  }
}

class _MemberRow extends StatelessWidget {
  const _MemberRow({
    required this.member,
    required this.name,
    this.share,
    this.truck,
  });

  final PoolMember member;
  final String name;

  /// The member's transport in the shared truck against alone; null when the
  /// pool does not know its truck cost.
  final TruckShare? truck;

  /// The member's share in whole rupees; null while there is no offer.
  final int? share;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final kg = l10n.poolMemberKg(member.quantityKg);
    final shareText = share == null
        ? null
        : l10n.poolMemberShare(formatRupees(l10n, share!));

    final truckText = truck == null
        ? null
        : l10n.poolMemberTruck(
            formatRupees(l10n, truck!.sharedRupees),
            formatRupees(l10n, truck!.aloneRupees),
          );

    return Semantics(
      container: true,
      label: [name, kg, ?shareText, ?truckText].join(', '),
      excludeSemantics: true,
      child: Card(
        color: member.isYou ? AppColors.onPrimary : null,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          // Stacked, not side by side: at 200% text a name, a weight and a
          // rupee share do not fit on one line of a phone.
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: text.bodyLarge?.copyWith(
                  fontWeight: member.isYou ? FontWeight.w800 : null,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.md,
                children: [
                  Text(kg, style: text.bodyLarge),
                  // Same size as the weight, so the two share a baseline.
                  if (shareText != null) Text(shareText, style: text.bodyLarge),
                ],
              ),
              if (truckText != null) Text(truckText, style: text.bodyMedium),
            ],
          ),
        ),
      ),
    );
  }
}

/// Transport alone against one shared truck, and whether every farmer comes
/// out ahead. The verdict is in words, with an icon that repeats it.
class _SavingsCard extends StatelessWidget {
  const _SavingsCard({required this.savings});

  final PoolSavings savings;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final fair = savings.everyoneSaves;

    return Semantics(
      container: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.hero),
          border: Border.all(color: AppColors.sage, width: 1.5),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(l10n.poolSavingsTitle, style: text.titleLarge),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                l10n.poolSavingsAlone(formatRupees(l10n, savings.aloneRupees)),
                style: text.bodyLarge,
              ),
              Text(
                l10n.poolSavingsShared(
                  formatRupees(l10n, savings.sharedRupees),
                ),
                style: text.bodyLarge,
              ),
              if (savings.savingRupees > 0) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  l10n.poolSavingsSaved(
                    formatRupees(l10n, savings.savingRupees),
                  ),
                  style: text.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.sm),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ExcludeSemantics(
                    child: Icon(
                      fair ? Icons.check_circle : Icons.warning_amber_rounded,
                      color: fair ? AppColors.primary : AppColors.alert,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      fair
                          ? l10n.poolSavingsEveryone
                          : l10n.poolSavingsNotEveryone,
                      style: text.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(l10n.poolSavingsNote, style: text.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}
