import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/api_client.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/tokens.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/motion/motion.dart';
import '../../shared/motion/pressable.dart';
import '../../shared/widgets/brand_app_bar.dart';
import 'welcome_scenes.dart';

/// Three moving pages on what the app does, shown once after the language is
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
    if (Motion.reduced(context)) {
      _pages.jumpToPage(_page + 1);
      return;
    }
    _pages.nextPage(
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeInOutCubic,
    );
  }

  /// Where the swipe is, between 0 and the last page.
  double get _position {
    if (!_pages.hasClients || !_pages.position.haveDimensions) {
      return _page.toDouble();
    }
    return _pages.page ?? _page.toDouble();
  }

  static const _skies = [
    (AppSkyColors.speakTop, AppSkyColors.speakLow),
    (AppSkyColors.sellTop, AppSkyColors.sellLow),
    (AppSkyColors.poolTop, AppSkyColors.poolLow),
  ];

  /// The sky, blended between the two pages the swipe is between.
  static LinearGradient _sky(double position) {
    final at = position.clamp(0.0, _count - 1.0);
    final from = at.floor();
    final (top, low) = _skies[from];
    final (nextTop, nextLow) = _skies[math.min(from + 1, _count - 1)];
    return LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        Color.lerp(top, nextTop, at - from)!,
        Color.lerp(low, nextLow, at - from)!,
      ],
      stops: const [0, 0.5],
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // So no page opens before its pictures are ready.
    for (final scene in WelcomeScene.values) {
      for (final art in scene.art) {
        precacheImage(art.image, context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final last = _page == _count - 1;
    final pages = [
      (WelcomeScene.speak, l10n.welcomeSpeakTitle, l10n.welcomeSpeakBody),
      (WelcomeScene.sell, l10n.welcomeSellTitle, l10n.welcomeSellBody),
      (WelcomeScene.pool, l10n.welcomePoolTitle, l10n.welcomePoolBody),
    ];

    return AnimatedBuilder(
      animation: _pages,
      builder: (context, _) {
        final position = _position;
        return DecoratedBox(
          decoration: BoxDecoration(gradient: _sky(position)),
          child: Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              title: const BrandMark(),
              centerTitle: false,
              automaticallyImplyLeading: false,
              actions: [
                if (!last)
                  // At 2x a long word for Skip would run off a small phone.
                  MediaQuery.withClampedTextScaling(
                    maxScaleFactor: 1.3,
                    child: TextButton(
                      key: const Key('welcome-skip'),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.primaryDark,
                        minimumSize: const Size(
                          AppSizes.tapTarget,
                          AppSizes.tapTarget,
                        ),
                      ),
                      onPressed: _finish,
                      child: Text(l10n.welcomeSkip),
                    ),
                  ),
                const SizedBox(width: AppSpacing.sm),
              ],
            ),
            body: Column(
              children: [
                Expanded(
                  child: PageView(
                    controller: _pages,
                    onPageChanged: (page) => setState(() => _page = page),
                    children: [
                      for (final (i, (scene, title, body)) in pages.indexed)
                        _WelcomePage(
                          scene: scene,
                          delta: (i - position).clamp(-1.0, 1.0),
                          title: title,
                          body: body,
                        ),
                    ],
                  ),
                ),
                ColoredBox(
                  color: AppColors.surface,
                  child: SafeArea(
                    top: false,
                    child: Column(
                      children: [
                        Semantics(
                          label: l10n.welcomePage(_page + 1, _count),
                          excludeSemantics: true,
                          child: _Dots(position: position, count: _count),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          child: SizedBox(
                            width: double.infinity,
                            child: Pressable(
                              child: FilledButton(
                                key: const Key('welcome-next'),
                                onPressed: _next,
                                child: Text(
                                  last ? l10n.welcomeStart : l10n.welcomeNext,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Dots that stretch towards the next page as the finger moves.
class _Dots extends StatelessWidget {
  const _Dots({required this.position, required this.count});

  final double position;
  final int count;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      for (var i = 0; i < count; i++)
        Builder(
          builder: (context) {
            final near = (1 - (position - i).abs()).clamp(0.0, 1.0);
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
              width: 10 + 26 * near,
              height: 10,
              decoration: BoxDecoration(
                color: Color.lerp(AppColors.control, AppColors.primary, near),
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
            );
          },
        ),
    ],
  );
}

/// The moving scene above a white sheet with the words. At large text the
/// sheet grows and the page scrolls.
class _WelcomePage extends StatelessWidget {
  const _WelcomePage({
    required this.scene,
    required this.delta,
    required this.title,
    required this.body,
  });

  final WelcomeScene scene;
  final double delta;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final width = MediaQuery.sizeOf(context).width;
    final words = (1 - delta.abs() * 1.6).clamp(0.0, 1.0);
    return LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: box.maxHeight),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SizedBox(
                // Leaves room for the words; 0.62 keeps them above the fold.
                height: box.maxHeight * 0.62,
                width: double.infinity,
                child: ClipRect(
                  child: WelcomeSceneView(scene: scene, delta: delta),
                ),
              ),
              // The ground shows behind the sheet's round corners.
              ColoredBox(
                color: scene == WelcomeScene.pool
                    ? AppArtColors.roadNear
                    : AppArtColors.fieldShade,
                child: Container(
                  width: double.infinity,
                  constraints: BoxConstraints(minHeight: box.maxHeight * 0.38),
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: const BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(AppRadius.pill),
                    ),
                  ),
                  child: Opacity(
                    opacity: words,
                    alwaysIncludeSemantics: true,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Transform.translate(
                          offset: Offset(delta * width * 0.3, 0),
                          child: Semantics(
                            header: true,
                            child: Text(
                              title,
                              style: text.displaySmall?.copyWith(
                                color: AppColors.primaryDark,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Transform.translate(
                          offset: Offset(delta * width * 0.6, 0),
                          child: Text(
                            body,
                            style: text.bodyLarge,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
