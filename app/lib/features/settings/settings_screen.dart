import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/api_client.dart';
import '../../core/app_language.dart';
import '../../core/profile.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/tokens.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/brand_app_bar.dart';
import '../../shared/widgets/title_band.dart';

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
            icon: Icons.translate,
            title: l10n.settingsLanguage,
            value: language.nativeName,
            onTap: () => showLanguageSheet(context),
          ),
          _SettingsRow(
            key: const Key('settings-profile'),
            icon: Icons.agriculture_outlined,
            title: l10n.settingsProfile,
            value: profile == null
                ? l10n.settingsProfileEmpty
                : [
                    profile.name,
                    if (profile.village.isNotEmpty) profile.village,
                  ].join(', '),
            onTap: () => context.push(AppRoutes.profile),
          ),
          _SettingsRow(
            key: const Key('settings-account'),
            icon: Icons.phone_android,
            title: l10n.settingsAccount,
            value: phone == null ? l10n.settingsGuest : '+91 $phone',
            action: phone == null ? l10n.settingsSignIn : l10n.settingsSignOut,
            onTap: phone == null
                ? () => context.push(AppRoutes.signIn)
                : () => ref.read(signedInPhoneProvider.notifier).state = null,
          ),
          _SettingsRow(
            icon: Icons.info_outline,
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
            icon: Icons.eco_outlined,
            title: l10n.settingsAboutTitle,
            value: l10n.settingsAboutBody,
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

  final IconData icon;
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
                        child: Icon(icon, color: AppColors.secondary),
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
