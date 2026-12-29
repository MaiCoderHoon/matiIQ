import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/api_client.dart';
import '../../core/app_language.dart';
import '../../core/last_known_cache.dart';
import '../../core/profile.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/tokens.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/app_icon.dart';
import '../../shared/widgets/brand_app_bar.dart';
import '../../shared/widgets/title_band.dart';
import '../sell_smart/mandi_repository.dart' show cropMarketProvider;
import '../schemes/schemes_controller.dart' show schemeCatalogueProvider;

/// Language, farm profile, account and where the data comes from.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final language =
        ref.watch(selectedLanguageProvider) ?? AppLanguage.defaultLanguage;
    final profile = ref.watch(farmerProfileProvider);
    final phone = ref.watch(signedInPhoneProvider);
    final source = ref.watch(dataSourceProvider).valueOrNull;
    final offline = ref.watch(demoOfflineProvider);

    return Scaffold(
      appBar: const BrandAppBar(showBell: false),
      body: BandedList(
        band: TitleBand(
          title: l10n.settingsTitle,
          subtitle: l10n.settingsSubtitle,
          art: BandArt.none,
        ),
        children: [
          _SettingsRow(
            key: const Key('settings-language'),
            icon: const Icon(Icons.translate),
            title: l10n.settingsLanguage,
            value: language.nativeName,
            onTap: () => showLanguageSheet(context),
          ),
          _SettingsRow(
            key: const Key('settings-profile'),
            icon: const AppIcon(AppIcons.profile, size: 28),
            title: l10n.settingsProfile,
            value: profile == null
                ? l10n.settingsProfileEmpty
                : [
                    profile.name,
                    if (profile.village.isNotEmpty) profile.village,
                  ].join(', '),
            onTap: () => context.push(AppRoutes.profile),
          ),
          // Sign in is a demo with a fixed code; a connected app has none.
          if (ref.watch(apiClientProvider) == null)
            _SettingsRow(
              key: const Key('settings-account'),
              icon: const Icon(Icons.phone_android),
              title: l10n.settingsAccount,
              value: phone == null ? l10n.settingsGuest : '+91 $phone',
              action: phone == null ? l10n.settingsSignIn : l10n.settingsSignOut,
              onTap: phone == null
                  ? () => context.push(AppRoutes.signIn)
                  : () => ref.read(signedInPhoneProvider.notifier).state = null,
            ),
          _SettingsRow(
            icon: const Icon(Icons.info_outline),
            title: source == DataSource.scripted
                ? l10n.settingsDemoTitle
                : l10n.settingsServerTitle,
            value: switch (source) {
              DataSource.scripted => l10n.settingsDemoBody,
              DataSource.sampleServer => l10n.settingsServerSample,
              DataSource.liveServer => l10n.settingsServerLive,
              DataSource.offline => l10n.settingsServerOffline,
              null => l10n.settingsServerChecking,
            },
          ),
          _SettingsRow(
            key: const Key('settings-demo-story'),
            icon: const AppIcon(AppIcons.voiceChat, size: 28),
            title: l10n.settingsDemoStoryTitle,
            value: l10n.settingsDemoStoryBody,
            onTap: () => context.push(AppRoutes.demoStory),
          ),
          _SettingsRow(
            icon: const Icon(Icons.eco_outlined),
            title: l10n.settingsAboutTitle,
            value: l10n.settingsAboutBody,
          ),
          // Only the scripted data can pretend; a real server is unaffected.
          if (ref.watch(apiClientProvider) == null)
            _SettingsRow(
              key: const Key('settings-offline'),
              icon: const Icon(Icons.cloud_off_outlined),
              title: l10n.settingsOfflineTitle,
              value: offline ? l10n.settingsOfflineOn : l10n.settingsOfflineOff,
              action: offline ? l10n.settingsTurnOff : l10n.settingsTurnOn,
              onTap: () {
                ref.read(demoOfflineProvider.notifier).state = !offline;
                // Prices and schemes are kept between reads, so read them again
                // now, as the app would on its next visit.
                ref.invalidate(cropMarketProvider);
                ref.invalidate(schemeCatalogueProvider);
              },
            ),
        ],
      ),
    );
  }
}

/// One row: an icon, a title and its current value. A row with [onTap] is a
/// button and shows [action] (or a chevron) to say so.
class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    this.action,
    this.onTap,
  });

  final Widget icon;
  final String title;
  final String value;
  final String? action;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.card),
      side: const BorderSide(color: AppColors.line),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: MergeSemantics(
        child: Semantics(
          button: onTap != null,
          child: Material(
            color: AppColors.surface,
            shape: shape,
            child: InkWell(
              customBorder: shape,
              onTap: onTap,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: AppSizes.primaryControl,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: const BoxDecoration(
                          color: AppColors.sage,
                          shape: BoxShape.circle,
                        ),
                        child: IconTheme(
                          data: const IconThemeData(color: AppColors.secondary),
                          child: icon,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(title, style: text.titleMedium),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              value,
                              style: text.bodyMedium?.copyWith(
                                color: AppColors.inkSecondary,
                              ),
                            ),
                            if (action != null) ...[
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                action!,
                                style: text.labelLarge?.copyWith(
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (onTap != null && action == null)
                        const Icon(
                          Icons.chevron_right,
                          color: AppColors.inkSecondary,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
