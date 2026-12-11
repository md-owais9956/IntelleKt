import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../data/models/assistant_models.dart';
import '../../../shared/widgets/app_dialogs.dart';
import '../../../shared/widgets/math_text.dart';
import '../../../shared/widgets/pending_integration_card.dart';
import '../../../shared/widgets/responsive_body.dart';
import '../providers/assistant_controller.dart';
import '../widgets/assistant_toolbar.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/math_input_bar.dart';

/// AI Mathematics Assistant: conversational interface with curriculum context,
/// hint / step-by-step / concept modes, maths input and structured solutions.
///
/// The backend has no AI route yet; replies come from AiAssistantService,
/// which currently reports "awaiting backend integration" and never invents
/// an answer.
class AssistantScreen extends ConsumerStatefulWidget {
  const AssistantScreen({super.key});

  @override
  ConsumerState<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends ConsumerState<AssistantScreen> {
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    });
  }

  void _send(String text, [AssistantMode? mode]) {
    ref.read(assistantChatProvider.notifier).send(text, modeOverride: mode);
  }

  Future<void> _confirmClear() async {
    final ok = await showConfirmDialog(
      context,
      title: 'Clear conversation?',
      message: 'This removes all messages in this chat.',
      confirmLabel: 'Clear',
      destructive: true,
      icon: Icons.delete_outline_rounded,
    );
    if (ok) ref.read(assistantChatProvider.notifier).clear();
  }

  @override
  Widget build(BuildContext context) {
    final messages = ref.watch(assistantChatProvider);
    final available = ref.watch(assistantAvailableProvider);
    final busy = messages.any((m) => m.status == ChatMessageStatus.sending);

    ref.listen<List<ChatMessage>>(assistantChatProvider, (prev, next) {
      if ((prev?.length ?? 0) != next.length ||
          (prev != null && prev.isNotEmpty && prev.last.status != next.last.status)) {
        _scrollToEnd();
      }
    });

    return Scaffold(
      appBar: AppBar(
        titleSpacing: AppSpacing.page,
        title: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(
                gradient: AppColors.brandGradient,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.auto_awesome_rounded,
                  size: 17, color: Colors.white),
            ),
            const SizedBox(width: AppSpacing.sm),
            const Text('Maths Assistant'),
          ],
        ),
        actions: [
          if (messages.isNotEmpty)
            IconButton(
              tooltip: 'Clear conversation',
              icon: const Icon(Icons.delete_sweep_outlined),
              onPressed: busy ? null : _confirmClear,
            ),
          const SizedBox(width: 4),
        ],
      ),
      body: ResponsiveBody(
        child: Column(
          children: [
            const AssistantToolbar(),
            if (!available)
              const Padding(
                padding: EdgeInsets.fromLTRB(
                    AppSpacing.page, 0, AppSpacing.page, AppSpacing.sm),
                child: PendingIntegrationCard(
                  dense: true,
                  icon: Icons.cloud_off_rounded,
                  title: 'Awaiting backend integration',
                  message: 'The AI endpoint is not part of the current '
                      'backend. You can compose questions, but no answers '
                      'will be generated until it is connected.',
                ),
              ),
            Expanded(
              child: messages.isEmpty
                  ? _EmptyConversation(onPrompt: _send)
                  : ListView.separated(
                      controller: _scrollController,
                      padding: const EdgeInsets.fromLTRB(AppSpacing.page,
                          AppSpacing.xs, AppSpacing.page, AppSpacing.lg),
                      itemCount: messages.length,
                      separatorBuilder: (_, __) =>
                          const SizedBox(height: AppSpacing.md),
                      itemBuilder: (context, i) {
                        final m = messages[i];
                        if (m.isStudent) return StudentBubble(message: m);
                        return AssistantBubble(
                          message: m,
                          onRetry: () => ref
                              .read(assistantChatProvider.notifier)
                              .retry(m.id),
                          onFollowUp: _send,
                        );
                      },
                    ),
            ),
            MathInputBar(onSend: _send, enabled: !busy),
          ],
        ),
      ),
    );
  }
}

/// Intro with example prompts. Prompts are questions for the student to send,
/// not pre-written answers.
class _EmptyConversation extends ConsumerWidget {
  const _EmptyConversation({required this.onPrompt});

  final void Function(String prompt, [AssistantMode? mode]) onPrompt;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final ctx = ref.watch(assistantContextProvider);

    final prompts = ctx.topicName != null
        ? [
            'Explain the key idea of ${ctx.topicName}',
            'Give me a hint to start a problem on ${ctx.topicName}',
            'What formulas are used in ${ctx.topicName}?',
          ]
        : [
            r'Find the Laplace transform of $t e^{2t}$',
            r'Evaluate $\int x \sin x \, dx$ step by step',
            r'Why does $\frac{d}{dx} e^{x} = e^{x}$?',
          ];

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.page),
      children: [
        const SizedBox(height: AppSpacing.md),
        Center(
          child: Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              borderRadius: AppRadius.lgAll,
            ),
            child: Icon(Icons.psychology_alt_outlined,
                size: 32, color: scheme.onPrimaryContainer),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text('Ask, then reason it through',
            textAlign: TextAlign.center, style: theme.textTheme.titleLarge),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Start with a hint and try the next step yourself. Each solution '
          'shows the rule behind every step, and the final answer stays '
          'hidden until you\'ve worked through it.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium
              ?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: AppSpacing.xl),
        Text('Try asking', style: theme.textTheme.labelLarge),
        const SizedBox(height: AppSpacing.xs),
        for (final p in prompts)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: Material(
              color: scheme.surface,
              shape: RoundedRectangleBorder(
                borderRadius: AppRadius.mdAll,
                side: BorderSide(color: scheme.outline),
              ),
              child: InkWell(
                borderRadius: AppRadius.mdAll,
                onTap: () => onPrompt(p),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.sm + 2),
                  child: Row(
                    children: [
                      Expanded(
                          child: MathText(p, style: theme.textTheme.bodyMedium)),
                      Icon(Icons.north_east_rounded,
                          size: 16, color: scheme.onSurfaceVariant),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
