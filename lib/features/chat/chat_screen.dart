import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../core/widgets/app_backdrop.dart';
import '../../core/widgets/brand_avatar.dart';
import '../../core/widgets/glass_surface.dart';
import 'chat_provider.dart';
import 'chat_state.dart';
import 'models/companion_interaction.dart';
import 'widgets/chat_input.dart';
import 'widgets/message_bubble.dart';

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _send(String text) {
    if (text.trim().isEmpty) return;
    ref.read(chatControllerProvider.notifier).sendMessage(text);
    _controller.clear();
  }

  /// Scroll after the new content has been laid out. The old code guessed with
  /// a 120ms delay and only ran on send, so Carely's replies arrived off-screen.
  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: AppLayout.medium,
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    // Scroll whenever the transcript grows or the typing indicator toggles.
    ref.listen<ChatState>(chatControllerProvider, (previous, next) {
      final grew = (previous?.messages.length ?? 0) != next.messages.length;
      final loadingChanged = previous?.isLoading != next.isLoading;
      if (grew || loadingChanged) _scrollToBottom();
    });

    final state = ref.watch(chatControllerProvider);
    final isNewConversation = state.messages.isEmpty;

    return Scaffold(
      body: AppBackdrop(
        child: SafeArea(
          bottom: false,
          child: PageWidth(
            maxWidth: 720,
            child: Column(
              children: [
                const _ChatHeader(),
                Expanded(
                  child: ListView(
                    controller: _scrollController,
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.xl,
                      AppSpacing.xxl,
                      AppSpacing.xl,
                      AppSpacing.md,
                    ),
                    children: [
                      if (isNewConversation) ...[
                        const _OpeningMoment(),
                        const SizedBox(height: AppSpacing.xxl),
                        const _CarelyNote(),
                        const SizedBox(height: AppSpacing.md),
                        Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.sm,
                          children: [
                            _PromptChip(
                              label: 'I feel a little off',
                              onTap: () => _send('I feel a little off today.'),
                            ),
                            _PromptChip(
                              label: 'Something happened',
                              onTap: () => _send(
                                'Something happened and I need to talk.',
                              ),
                            ),
                            _PromptChip(
                              label: 'Help me reset',
                              onTap: () => _send('Help me reset for tomorrow.'),
                            ),
                          ],
                        ),
                      ],
                      for (var i = 0; i < state.messages.length; i++) ...[
                        Builder(
                          builder: (_) {
                            final message = state.messages[i];
                            return MessageBubble(
                              text: message.text,
                              isUser: message.isUser,
                              timestamp: message.timestamp,
                            );
                          },
                        ),
                        // Only the latest reply's cues are still relevant —
                        // older ones would just be clutter by now.
                        if (i == state.lastAssistantMessageIndex &&
                            state.messages[i].interaction != null)
                          _InteractionCues(
                            interaction: state.messages[i].interaction!,
                            onChoose: (prompt) => _send(prompt),
                          ),
                      ],
                      if (state.isLoading) const _ListeningMoment(),
                      if (state.hasFailure)
                        _FailureNotice(
                          failure: state.failure!,
                          onRetry: () =>
                              ref.read(chatControllerProvider.notifier).retry(),
                          onSignIn: () =>
                              Navigator.pushNamed(context, '/login'),
                        ),
                    ],
                  ),
                ),
                ChatInput(
                  controller: _controller,
                  onSend: _send,
                  isSending: state.isLoading,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Floats a frosted-glass strip over the transcript — the "floating AI
/// avatar" chrome, always identifiable, never opaque enough to feel heavy.
class _ChatHeader extends StatelessWidget {
  const _ChatHeader();

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return GlassSurface(
      border: Border(bottom: BorderSide(color: palette.border)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xs,
          AppSpacing.sm,
          AppSpacing.xl,
          AppSpacing.md,
        ),
        child: Row(
          children: [
            IconButton(
              onPressed: () => Navigator.maybePop(context),
              tooltip: 'Back',
              icon: const Icon(Icons.arrow_back_rounded),
              color: palette.heading,
            ),
            const BrandAvatar.carely(size: 34),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Carely', style: context.texts.titleLarge),
                  Text('with you tonight', style: context.texts.bodySmall),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OpeningMoment extends StatelessWidget {
  const _OpeningMoment();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('This is your space.', style: context.texts.headlineLarge),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'No agenda. No need to make it sound okay.',
          style: context.texts.bodyLarge,
        ),
      ],
    );
  }
}

class _CarelyNote extends StatelessWidget {
  const _CarelyNote();

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md + 6),
      decoration: BoxDecoration(
        color: palette.surfaceMuted,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Carely remembered',
            style: context.texts.bodySmall?.copyWith(
              color: palette.accent,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'You have been trying to take better care of your mornings. '
            'How has this week felt so far?',
            style: context.texts.bodyLarge,
          ),
        ],
      ),
    );
  }
}

class _ListeningMoment extends StatelessWidget {
  const _ListeningMoment();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            width: 15,
            height: 15,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          const SizedBox(width: AppSpacing.sm),
          Text('Carely is with you...', style: context.texts.bodySmall),
        ],
      ),
    );
  }
}

/// Shown when a send fails, instead of a fake reply from Carely.
class _FailureNotice extends StatelessWidget {
  const _FailureNotice({
    required this.failure,
    required this.onRetry,
    required this.onSignIn,
  });

  final ChatFailure failure;
  final VoidCallback onRetry;
  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) {
    final unauthorized = failure == ChatFailure.unauthorized;

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.lg),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.danger.withValues(alpha: .1),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.danger.withValues(alpha: .3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            unauthorized
                ? 'Your session has ended. Sign in again and we can pick up '
                      'right where we left off.'
                : 'That message did not reach Carely. Your words are still '
                      'here — we can try again.',
            style: context.texts.bodyMedium?.copyWith(
              color: context.palette.heading,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Align(
            alignment: Alignment.centerLeft,
            child: unauthorized
                ? TextButton.icon(
                    onPressed: onSignIn,
                    icon: const Icon(Icons.login_rounded, size: 18),
                    label: const Text('Sign in'),
                  )
                : TextButton.icon(
                    onPressed: onRetry,
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    label: const Text('Try again'),
                  ),
          ),
        ],
      ),
    );
  }
}

/// The action chips, check-in prompts, and safety message that ride along
/// with Carely's latest reply.
class _InteractionCues extends StatelessWidget {
  const _InteractionCues({required this.interaction, required this.onChoose});

  final CompanionInteraction interaction;
  final ValueChanged<String> onChoose;

  @override
  Widget build(BuildContext context) {
    final caption = interaction.checkInPrompt ?? interaction.moodCheckInPrompt;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (interaction.safetyMessage != null) ...[
            _SafetyBanner(message: interaction.safetyMessage!),
            const SizedBox(height: AppSpacing.md),
          ],
          if (interaction.actions.isNotEmpty)
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final action in interaction.actions)
                  _PromptChip(
                    label: action.label,
                    onTap: () => onChoose(action.prompt),
                  ),
              ],
            ),
          if (caption != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              caption,
              style: context.texts.bodySmall?.copyWith(
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Carely's crisis-support message — always visible, never buried under a
/// chip or a dismiss action.
class _SafetyBanner extends StatelessWidget {
  const _SafetyBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.danger.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.danger.withValues(alpha: .4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.favorite_rounded, color: AppColors.danger, size: 20),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              message,
              style: context.texts.bodyMedium?.copyWith(
                color: context.palette.heading,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PromptChip extends StatefulWidget {
  const _PromptChip({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  State<_PromptChip> createState() => _PromptChipState();
}

class _PromptChipState extends State<_PromptChip> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: AnimatedScale(
        duration: AppLayout.fast,
        curve: Curves.easeOut,
        scale: _hovering ? 1.03 : 1,
        child: ActionChip(
          onPressed: widget.onTap,
          label: Text(widget.label),
          labelStyle: context.texts.bodyMedium?.copyWith(
            color: _hovering ? palette.onAccent : palette.heading,
            fontWeight: FontWeight.w600,
          ),
          backgroundColor: _hovering ? palette.accent : Colors.transparent,
          side: BorderSide(color: _hovering ? palette.accent : palette.border),
        ),
      ),
    );
  }
}
