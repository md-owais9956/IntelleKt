import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../data/models/assistant_models.dart';
import '../../../shared/widgets/math_text.dart';
import 'structured_solution_view.dart';

/// A student question (right-aligned, indigo).
class StudentBubble extends StatelessWidget {
  const StudentBubble({super.key, required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final maxWidth = MediaQuery.sizeOf(context).width * 0.82;
    return Align(
      alignment: Alignment.centerRight,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (message.mode != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 4, right: 4),
                child: Text(message.mode!.label,
                    style: theme.textTheme.labelSmall),
              ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: scheme.primary,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(18),
                  topRight: Radius.circular(18),
                  bottomLeft: Radius.circular(18),
                  bottomRight: Radius.circular(6),
                ),
              ),
              child: MathText(
                message.text,
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: scheme.onPrimary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// An assistant turn: typing indicator, failure notice or the reply.
class AssistantBubble extends StatelessWidget {
  const AssistantBubble({
    super.key,
    required this.message,
    required this.onRetry,
    required this.onFollowUp,
  });

  final ChatMessage message;
  final VoidCallback onRetry;

  /// Sends a follow-up prompt with an optional mode override.
  final void Function(String prompt, AssistantMode? mode) onFollowUp;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final Widget body;
    switch (message.status) {
      case ChatMessageStatus.sending:
        body = const _TypingIndicator();
      case ChatMessageStatus.failed:
        body = _FailureNotice(
          title: message.errorTitle ?? 'No answer',
          message: message.errorMessage ?? 'The assistant could not respond.',
          onRetry: onRetry,
        );
      case ChatMessageStatus.delivered:
        body = _ReplyContent(
          reply: message.reply!,
          mode: message.mode ?? AssistantMode.stepByStep,
          onFollowUp: onFollowUp,
        );
    }

    return Align(
      alignment: Alignment.centerLeft,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 30,
            height: 30,
            margin: const EdgeInsets.only(top: 2),
            decoration: const BoxDecoration(
              gradient: AppColors.brandGradient,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.auto_awesome_rounded,
                size: 16, color: Colors.white),
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: scheme.surface,
                border: Border.all(color: scheme.outline),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(6),
                  topRight: Radius.circular(18),
                  bottomLeft: Radius.circular(18),
                  bottomRight: Radius.circular(18),
                ),
              ),
              child: body,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReplyContent extends StatelessWidget {
  const _ReplyContent({
    required this.reply,
    required this.mode,
    required this.onFollowUp,
  });

  final AssistantReply reply;
  final AssistantMode mode;
  final void Function(String prompt, AssistantMode? mode) onFollowUp;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (reply.verified == true) ...[
          const Row(
            children: [
              Icon(Icons.verified_rounded, size: 16, color: AppColors.success),
              SizedBox(width: 4),
              Text('Result verified symbolically',
                  style: TextStyle(
                      color: AppColors.success,
                      fontSize: 12,
                      fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
        if (reply.text.isNotEmpty)
          MathText(reply.text, style: theme.textTheme.bodyMedium),
        if (reply.solution != null) ...[
          if (reply.text.isNotEmpty) const SizedBox(height: AppSpacing.md),
          StructuredSolutionView(solution: reply.solution!, mode: mode),
        ],
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final f in reply.followUps)
              ActionChip(
                label: Text(f),
                onPressed: () => onFollowUp(f, null),
              ),
            ActionChip(
              avatar: const Icon(Icons.lightbulb_outline_rounded, size: 16),
              label: const Text('Give me a hint'),
              onPressed: () => onFollowUp(
                  'Give me a hint for the next step.', AssistantMode.hint),
            ),
            ActionChip(
              avatar: const Icon(Icons.replay_rounded, size: 16),
              label: const Text('Another example'),
              onPressed: () => onFollowUp(
                  'Show me another example of the same kind.',
                  AssistantMode.stepByStep),
            ),
            ActionChip(
              avatar: const Icon(Icons.school_outlined, size: 16),
              label: const Text('Explain the concept'),
              onPressed: () => onFollowUp(
                  'Explain the concept behind this.', AssistantMode.concept),
            ),
          ],
        ),
      ],
    );
  }
}

class _FailureNotice extends StatelessWidget {
  const _FailureNotice({
    required this.title,
    required this.message,
    required this.onRetry,
  });

  final String title;
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.info_outline_rounded,
                size: 18, color: AppColors.warning),
            const SizedBox(width: 6),
            Expanded(child: Text(title, style: theme.textTheme.titleSmall)),
          ],
        ),
        const SizedBox(height: 4),
        Text(message, style: theme.textTheme.bodySmall),
        const SizedBox(height: AppSpacing.xs),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text('Retry'),
          ),
        ),
      ],
    );
  }
}

class _TypingIndicator extends StatefulWidget {
  const _TypingIndicator();

  @override
  State<_TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<_TypingIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1000),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return SizedBox(
      height: 20,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) {
            final t = (_controller.value - i * 0.18) % 1.0;
            final opacity = 0.3 + 0.7 * (t < 0.5 ? t * 2 : (1 - t) * 2);
            return Container(
              width: 8,
              height: 8,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              decoration: BoxDecoration(
                color: color.withValues(alpha: opacity.clamp(0.0, 1.0)),
                shape: BoxShape.circle,
              ),
            );
          }),
        ),
      ),
    );
  }
}
