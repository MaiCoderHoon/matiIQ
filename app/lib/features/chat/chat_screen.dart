import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_language.dart';
import '../../core/theme/tokens.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/mic_button.dart';
import 'chat_controller.dart';

/// Voice chat: scripted answers, spoken from pre-recorded clips. The typed
/// field is the fallback when the user would rather not use the mic.
class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _scroll = ScrollController();
  final _text = TextEditingController();

  @override
  void dispose() {
    _scroll.dispose();
    _text.dispose();
    super.dispose();
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
    });
  }

  void _submit(String value) {
    final accepted = ref.read(chatControllerProvider.notifier).submitText(value);
    if (accepted) _text.clear();
  }

  static String _micLabel(AppLocalizations l10n, MicState state) =>
      switch (state) {
        MicState.idle => l10n.micIdle,
        MicState.listening => l10n.micListening,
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
    final examples = ref.read(voiceAssistantProvider).exampleQuestions(language);

    ref.listen(chatControllerProvider.select((s) => s.messages.length), (
      _,
      _,
    ) {
      _scrollToEnd();
    });

    return Scaffold(
      appBar: AppBar(title: Text(l10n.chatTitle)),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scroll,
              padding: const EdgeInsets.all(AppSpacing.md),
              itemCount: chat.messages.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return _Bubble(
                    role: ChatRole.assistant,
                    text: l10n.chatGreeting,
                    suggestions: chat.messages.isEmpty ? examples : const [],
                    onSuggestion: _submit,
                  );
                }
                final message = chat.messages[index - 1];
                final speaking = chat.mic == MicState.speaking &&
                    chat.speakingMessageId == message.id;
                return _Bubble(
                  role: message.role,
                  text: message.isError ? l10n.chatError : message.text,
                  suggestions: message.suggestions,
                  onSuggestion: _submit,
                  replay: message.clipAsset == null
                      ? null
                      : _Replay(
                          playing: speaking,
                          label: speaking ? l10n.chatStopReplay : l10n.chatReplay,
                          onPressed: () => controller.replay(message.id),
                        ),
                );
              },
            ),
          ),
          SafeArea(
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
                  Text(
                    _micLabel(l10n, chat.mic),
                    style: Theme.of(context).textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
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
/// are cream with a hairline border, left-aligned.
class _Bubble extends StatelessWidget {
  const _Bubble({
    required this.role,
    required this.text,
    required this.suggestions,
    required this.onSuggestion,
    this.replay,
  });

  final ChatRole role;
  final String text;
  final List<String> suggestions;
  final ValueChanged<String> onSuggestion;
  final _Replay? replay;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isUser = role == ChatRole.user;
    final bubble = Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: isUser ? AppColors.primary : AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: isUser ? null : Border.all(color: AppColors.line),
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

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Align(
        alignment: isUser
            ? AlignmentDirectional.centerEnd
            : AlignmentDirectional.centerStart,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.sizeOf(context).width * 0.85,
          ),
          child: isUser ? bubble : _Enter(child: bubble),
        ),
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
        child: Transform.translate(offset: Offset(0, 8 * (1 - t)), child: child),
      ),
    );
  }
}
