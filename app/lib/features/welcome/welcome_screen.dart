import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/api_client.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/tokens.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/app_icon.dart';
import '../../shared/widgets/art.dart';
import '../../shared/widgets/brand_app_bar.dart';

/// Three short pages on what the app does, shown once after the language is
/// picked. Skip and the last page's button both lead to sign in.
class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
  final _pages = PageController();
  int _page = 0;

  static const _count = 3;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  // Sign in is a demo with a fixed code, so a connected app goes straight on.
  void _finish() => context.go(
    ref.read(apiClientProvider) == null ? AppRoutes.signIn : AppRoutes.profile,
  );

  void _next() {
    if (_page == _count - 1) {
      _finish();
      return;
    }
    _pages.nextPage(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final last = _page == _count - 1;
    final pages = [
      (
        const AppIcon(AppIcons.voiceChat),
        l10n.welcomeSpeakTitle,
        l10n.welcomeSpeakBody,
      ),
      (
        const AppIcon(AppIcons.sellSmart),
        l10n.welcomeSellTitle,
        l10n.welcomeSellBody,
      ),
      (
        const AppIcon(AppIcons.villagePool),
        l10n.welcomePoolTitle,
        l10n.welcomePoolBody,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const BrandMark(),
        centerTitle: false,
        automaticallyImplyLeading: false,
        actions: [
          if (!last)
            TextButton(
              key: const Key('welcome-skip'),
              style: TextButton.styleFrom(
                minimumSize: const Size(AppSizes.tapTarget, AppSizes.tapTarget),
              ),
              onPressed: _finish,
              child: Text(l10n.welcomeSkip),
            ),
          const SizedBox(width: AppSpacing.sm),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _pages,
                onPageChanged: (page) => setState(() => _page = page),
                children: [
                  for (final (i, (icon, title, body)) in pages.indexed)
                    _WelcomePage(
                      index: i,
                      icon: icon,
                      title: title,
                      body: body,
                    ),
                ],
              ),
            ),
            Semantics(
              label: l10n.welcomePage(_page + 1, _count),
              excludeSemantics: true,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < _count; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xs,
                      ),
                      width: i == _page ? 24 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: i == _page
                            ? AppColors.primary
                            : AppColors.control,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  key: const Key('welcome-next'),
                  onPressed: _next,
                  child: Text(last ? l10n.welcomeStart : l10n.welcomeNext),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WelcomePage extends StatelessWidget {
  const _WelcomePage({
    required this.index,
    required this.icon,
    required this.title,
    required this.body,
  });

  final int index;
  final Widget icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        children: [
          Container(
            width: 200,
            height: 200,
            decoration: const BoxDecoration(
              color: AppColors.sageSoft,
              shape: BoxShape.circle,
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned(
                  bottom: 24,
                  child: index == 2
                      ? const VillageArt(width: 150)
                      : const PaddyArt(size: 110),
                ),
                Positioned(
                  top: 24,
                  child: Container(
                    width: 56,
                    height: 56,
                    decoration: const BoxDecoration(
                      color: AppColors.surface,
                      shape: BoxShape.circle,
                    ),
                    child: IconTheme(
                      data: const IconThemeData(
                        color: AppColors.primary,
                        size: 32,
                      ),
                      child: icon,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Semantics(
            header: true,
            child: Text(
              title,
              style: text.headlineSmall,
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(body, style: text.bodyLarge, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
