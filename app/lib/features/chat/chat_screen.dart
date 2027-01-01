import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_language.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/tokens.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/motion/entrance.dart';
import '../../shared/motion/motion.dart';
import '../../shared/widgets/art.dart';
import '../../shared/widgets/brand_app_bar.dart';
import '../../shared/widgets/mic_button.dart';
import '../../shared/widgets/title_band.dart';
import '../../shared/widgets/verdict_card.dart';
import '../sell_smart/mandi_repository.dart';
import 'chat_controller.dart';
import 'voice_assistant.dart';
import 'voice_recorder.dart';
import 'whatsapp_call.dart';

/// Voice chat. With a backend the question is recorded and the answer is read
/// aloud; in demo mode both are scripted and pre-recorded. The typed field is the fallback when the user would rather not use the mic.
class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key, this.initialQuestion});

  /// Typed into the field when the chat opens, ready to send. It is never sent
  /// for the user.
  final String? initialQuestion;

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _scroll = ScrollController();
  late final TextEditingController _text;

  @override
  void initState() {
    super.initState();
    _text = TextEditingController(text: widget.initialQuestion?.trim());
  }

  @override
  void dispose() {
    _scroll.dispose();
    _text.dispose();
    super.dispose();
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      // A newer scroll cancels an older one mid-way, and the list can grow
      // while it runs (the verdict card arriving), so once the animation ends
      // the list snaps to wherever the end is now.
      _scroll
          .animateTo(
            _scroll.position.maxScrollExtent,
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
          )
          .whenComplete(() {
            if (!mounted || !_scroll.hasClients) return;
            final position = _scroll.position;
            if (position.pixels < position.maxScrollExtent) {
              _scroll.jumpTo(position.maxScrollExtent);
            }
          });
    });
  }

  void _submit(String value) {
    final accepted = ref
        .read(chatControllerProvider.notifier)
        .submitText(value);
    if (accepted) _text.clear();
  }

  Future<void> _openSettings() async {
    try {
      await ref.read(appSettingsOpenerProvider)();
    } catch (error) {
      // Nothing more to do: the farmer can still type the question.
      debugPrint('ChatScreen: could not open settings: $error');
    }
  }

  Future<void> _callOnWhatsApp() async {
    final link = ref.read(whatsAppCallConfigProvider).link;
    final opened = await ref.read(whatsAppLauncherProvider).open(link);
    if (opened || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context).chatCallWhatsAppFailed),
      ),
    );
  }

  /// The name of [target] a farmer using [ui] can read: English in the English
  /// app, its own script otherwise.
  static String _languageName(AppLanguage ui, AppLanguage target) =>
      ui == AppLanguage.english ? target.englishName : target.nativeName;

  static String _problemText(AppLocalizations l10n, VoiceProblem problem) =>
      switch (problem) {
        VoiceProblem.failed => l10n.chatError,
        VoiceProblem.offline => l10n.chatOffline,
        VoiceProblem.notHeard => l10n.chatNotHeard,
        VoiceProblem.micBlocked => l10n.chatMicBlocked,
        VoiceProblem.voiceDown => l10n.chatVoiceDown,
      };

  /// The button under a failed answer, if one helps. Only the newest answer
  /// has one: an older failure is history.
  _BubbleAction? _actionFor(
    AppLocalizations l10n,
    ChatMessage message, {
    required bool newest,
    required bool idle,
    required VoidCallback retry,
  }) {
    if (!newest) return null;
    return switch (message.problem) {
      VoiceProblem.notHeard when idle => _BubbleAction(
        label: l10n.chatTryAgain,
        icon: Icons.mic,
        onPressed: retry,
      ),
      VoiceProblem.micBlocked => _BubbleAction(
        label: l10n.chatOpenSettings,
        icon: Icons.settings_outlined,
        onPressed: _openSettings,
      ),
      _ => null,
    };
  }

  String _micLabel(AppLocalizations l10n, MicState state) => switch (state) {
    MicState.idle => l10n.micIdle,
    MicState.listening =>
      ref.read(voiceRecorderProvider) == null
          ? l10n.micListening
          : l10n.micRecording,
    MicState.thinking => l10n.micThinking,
    MicState.speaking => l10n.micSpeaking,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final chat = ref.watch(chatControllerProvider);
    final controller = ref.read(chatControllerProvider.notifier);
    final language =
        ref.watch(selectedLanguageProvider) ?? AppLanguage.defaultLanguage;
    final examples = ref
        .read(voiceAssistantProvider)
        .exampleQuestions(language);

    ref.listen(chatControllerProvider.select((s) => s.messages.length), (_, _) {
      _scrollToEnd();
    });

    return Scaffold(
      appBar: const BrandAppBar(),
      body: Column(
        children: [
          Expanded(
            child: BandedList.builder(
              controller: _scroll,
              band: TitleBand(
                title: l10n.chatTitle,
                subtitle: l10n.chatSubtitle,
                art: BandArt.none,
              ),
              itemCount: chat.messages.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return _Bubble(
                    role: ChatRole.assistant,
                    text: l10n.chatGreeting,
                    // Under the greeting, not in the dock: the dock does not
                    // scroll, and a second 56dp button there does not fit a
                    // small phone at 200% text.
                    action: ref.watch(showWhatsAppCallProvider)
                        ? _BubbleAction(
                            label: l10n.chatCallWhatsApp,
                            icon: Icons.call,
                            onPressed: _callOnWhatsApp,
                          )
                        : null,
                    suggestions: chat.messages.isEmpty ? examples : const [],
                    onSuggestion: _submit,
                  );
                }
                final message = chat.messages[index - 1];
                final speaking =
                    chat.mic == MicState.speaking &&
                    chat.speakingMessageId == message.id;
                return Entrance(
                  key: ValueKey(message.id),
                  // From the side of whoever is speaking.
                  offset: Offset(message.role == ChatRole.user ? 50 : -50, 16),
                  scaleFrom: 0.85,
                  curve: Motion.overshoot,
                  child: _Bubble(
                    role: message.role,
                    text: switch (message.problem) {
                      null => message.text,
                      final problem => _problemText(l10n, problem),
                    },
                    note: switch (message.noVoiceIn) {
                      null => null,
                      final target => l10n.chatNoVoice(
                        _languageName(language, target),
                      ),
                    },
                    action: _actionFor(
                      l10n,
                      message,
                      newest: index == chat.messages.length,
                      idle: chat.mic == MicState.idle,
                      retry: controller.tapMic,
                    ),
                    suggestions: message.suggestions,
                    onSuggestion: _submit,
                    verdictCrop: message.verdictCrop,
                    // Only the newest answer pulls the list down when its card
                    // arrives; an older card resolving must not move the user.
                    onVerdictResolved: index == chat.messages.length
                        ? _scrollToEnd
                        : null,
                    replay: !message.hasSound
                        ? null
                        : _Replay(
                            playing: speaking,
                            label: speaking
                                ? l10n.chatStopReplay
                                : l10n.chatReplay,
                            onPressed: () => controller.replay(message.id),
                          ),
                  ),
                );
              },
            ),
          ),
          // The mic dock: a sage panel with rounded top corners, so the
          // controls read as one place to speak or type.
          DecoratedBox(
            decoration: const BoxDecoration(
              color: AppColors.sageSoft,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(AppRadius.hero),
              ),
              border: Border(
                top: BorderSide(color: AppColors.sage, width: 1.5),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.sm,
                  AppSpacing.md,
                  AppSpacing.md,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _text,
                            minLines: 1,
                            maxLines: 3,
                            textInputAction: TextInputAction.send,
                            onSubmitted: _submit,
                            decoration: InputDecoration(
                              hintText: l10n.chatInputHint,
                              filled: true,
                              fillColor: AppColors.surface,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        IconButton.filled(
                          tooltip: l10n.chatSend,
                          onPressed: () => _submit(_text.text),
                          icon: const Icon(Icons.send),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    MicButton(
                      state: chat.mic,
                      label: _micLabel(l10n, chat.mic),
                      onPressed: controller.tapMic,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    if (chat.recording)
                      _RecordingTimer(
                        longest: ref.watch(longestQuestionProvider),
                        hint: l10n.micTapToStop,
                      )
                    else
                      Text(
                        _micLabel(l10n, chat.mic),
                        style: Theme.of(context).textTheme.bodySmall,
                        textAlign: TextAlign.center,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A button under a bubble's text, such as "Try again".
class _BubbleAction {
  const _BubbleAction({
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;
}

/// How long the recording has run, out of the longest it can run, with the
/// hint that a tap ends it. Counts from the moment it appears, which is the
/// moment the recording starts.
class _RecordingTimer extends StatefulWidget {
  const _RecordingTimer({required this.longest, required this.hint});

  final Duration longest;
  final String hint;

  @override
  State<_RecordingTimer> createState() => _RecordingTimerState();
}

class _RecordingTimerState extends State<_RecordingTimer> {
  int _seconds = 0;
  late final Timer _tick;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_seconds < widget.longest.inSeconds) setState(() => _seconds++);
    });
  }

  @override
  void dispose() {
    _tick.cancel();
    super.dispose();
  }

  static String _clock(int seconds) =>
      '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Left out of screen readers: it changes every second, and the mic's
        // own label already says it is recording.
        ExcludeSemantics(
          child: Text(
            '${_clock(_seconds)} / ${_clock(widget.longest.inSeconds)}',
            style: text.bodyLarge?.copyWith(
              fontWeight: FontWeight.w600,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
            textAlign: TextAlign.center,
          ),
        ),
        Text(widget.hint, style: text.bodySmall, textAlign: TextAlign.center),
      ],
    );
  }
}

class _Replay {
  const _Replay({
    required this.playing,
    required this.label,
    required this.onPressed,
  });

  final bool playing;
  final String label;
  final VoidCallback onPressed;
}

/// One chat bubble. The user's are green and right-aligned; the assistant's
/// are soft sage, left-aligned, beside the brand leaf. The corner nearest the
/// speaker is squared off, like a speech tail.
class _Bubble extends StatelessWidget {
  const _Bubble({
    required this.role,
    required this.text,
    required this.suggestions,
    required this.onSuggestion,
    this.note,
    this.action,
    this.replay,
    this.verdictCrop,
    this.onVerdictResolved,
  });

  final ChatRole role;
  final String text;

  /// A line in small type under the text, or null for none.
  final String? note;

  /// A button under the text, for an answer that failed.
  final _BubbleAction? action;
  final List<String> suggestions;
  final ValueChanged<String> onSuggestion;
  final _Replay? replay;

  /// Shows this crop's verdict card under the bubble.
  final Crop? verdictCrop;
  final VoidCallback? onVerdictResolved;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isUser = role == ChatRole.user;
    final bubble = Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: isUser ? AppColors.primary : AppColors.sageSoft,
        borderRadius: BorderRadiusDirectional.only(
          topStart: const Radius.circular(AppRadius.card),
          topEnd: const Radius.circular(AppRadius.card),
          bottomStart: Radius.circular(isUser ? AppRadius.card : AppRadius.sm),
          bottomEnd: Radius.circular(isUser ? AppRadius.sm : AppRadius.card),
        ),
        border: isUser ? null : Border.all(color: AppColors.sage),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            text,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: isUser ? AppColors.onPrimary : AppColors.ink,
            ),
          ),
          if (note != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(note!, style: theme.textTheme.bodySmall),
          ],
          if (action != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: FilledButton.tonalIcon(
                onPressed: action!.onPressed,
                icon: Icon(action!.icon),
                label: Text(action!.label),
              ),
            ),
          ],
          if (replay != null)
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: IconButton(
                tooltip: replay!.label,
                onPressed: replay!.onPressed,
                icon: Icon(
                  replay!.playing
                      ? Icons.stop_circle_outlined
                      : Icons.volume_up_outlined,
                ),
              ),
            ),
          if (suggestions.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final question in suggestions)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: SuggestionChip(
                      text: question,
                      onTap: () => onSuggestion(question),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );

    // The assistant's bubbles give up the leaf's width, so both sides end at
    // the same distance from the far edge.
    final maxWidth =
        MediaQuery.sizeOf(context).width * 0.85 -
        (isUser ? 0 : _avatarSize + AppSpacing.sm);
    final crop = verdictCrop;
    // The card sits under its answer, as wide as the widest bubble, and enters
    // with it.
    final answer = crop == null
        ? bubble
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              bubble,
              SizedBox(
                width: maxWidth,
                child: _VerdictAttachment(
                  crop: crop,
                  onResolved: onVerdictResolved,
                ),
              ),
            ],
          );

    final content = ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: isUser ? bubble : _Enter(child: answer),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Align(
        alignment: isUser
            ? AlignmentDirectional.centerEnd
            : AlignmentDirectional.centerStart,
        child: isUser
            ? content
            : Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox.square(
                    dimension: _avatarSize,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.sage,
                        shape: BoxShape.circle,
                      ),
                      child: Center(child: BrandLeaf(size: 22)),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Flexible(child: content),
                ],
              ),
      ),
    );
  }

  static const double _avatarSize = 36;
}

/// The verdict card for [crop], with the button that opens Sell Smart on it.
/// Shows nothing while the prices load or if they cannot be loaded, so the
/// answer is still readable as plain text.
class _VerdictAttachment extends ConsumerWidget {
  const _VerdictAttachment({required this.crop, required this.onResolved});

  final Crop crop;
  final VoidCallback? onResolved;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // The card appears a moment after the answer, once its prices arrive.
    // Scroll again then, or its button can be left below the fold. When the
    // prices are already loaded the card is there from the first frame and
    // this never fires.
    ref.listen(cropMarketProvider(crop), (previous, next) {
      if (next.hasValue) onResolved?.call();
    });

    final market = ref.watch(cropMarketProvider(crop)).valueOrNull;
    if (market == null || market.history.isEmpty) {
      return const SizedBox.shrink();
    }
    final verdict = adviseSale(market).verdict;
    if (verdict == null) return const SizedBox.shrink();

    final language =
        ref.watch(selectedLanguageProvider) ?? AppLanguage.defaultLanguage;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: VerdictCard(
        crop: crop,
        price: market.history.last,
        mandiName: market.referenceMandi.name(language),
        verdict: verdict,
        onSeeMandiList: () => context.push(AppRoutes.sellSmartFor(crop)),
      ),
    );
  }
}

/// A tappable example question, as wide as its bubble.
///
/// Not a Material `ActionChip`: that sizes itself to its text and keeps its
/// label on one fading line, which cut longer questions off in the browser.
/// Here the label wraps against a definite width and the pill grows with it.
class SuggestionChip extends StatelessWidget {
  const SuggestionChip({super.key, required this.text, required this.onTap});

  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.pill),
    );
    return Semantics(
      button: true,
      child: Material(
        color: AppColors.surface,
        shape: shape.copyWith(side: const BorderSide(color: AppColors.line)),
        child: InkWell(
          customBorder: shape,
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSizes.tapTarget),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              child: Center(
                child: Text(
                  text,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelLarge,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Answers fade in over 200 ms with an 8 px rise (design decision 4A); with
/// reduce-motion on they simply appear.
class _Enter extends StatelessWidget {
  const _Enter({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 200),
      curve: const Cubic(0.16, 1, 0.3, 1),
      child: child,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, 8 * (1 - t)),
          child: child,
        ),
      ),
    );
  }
}
