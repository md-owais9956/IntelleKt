import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../data/models/assistant_models.dart';
import '../../../shared/widgets/math_text.dart';

/// Renders the report's five-part solution structure:
/// problem statement -> steps (rule + working + explanation) -> final answer.
///
/// Encourages reasoning: in hint mode steps are revealed one at a time, and
/// the final answer is always hidden until the student asks for it.
class StructuredSolutionView extends StatefulWidget {
  const StructuredSolutionView({
    super.key,
    required this.solution,
    required this.mode,
  });

  final StructuredSolution solution;
  final AssistantMode mode;

  @override
  State<StructuredSolutionView> createState() => _StructuredSolutionViewState();
}

class _StructuredSolutionViewState extends State<StructuredSolutionView> {
  late int _revealed =
      widget.mode == AssistantMode.hint ? 1 : widget.solution.steps.length;
  bool _answerShown = false;

  bool get _allStepsShown => _revealed >= widget.solution.steps.length;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final steps = widget.solution.steps;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.solution.problemStatement.isNotEmpty) ...[
          const _Label(text: 'Problem', icon: Icons.help_outline_rounded),
          const SizedBox(height: 6),
          MathText(widget.solution.problemStatement,
              style: theme.textTheme.bodyLarge),
          const SizedBox(height: AppSpacing.md),
        ],
        if (steps.isNotEmpty) ...[
          const _Label(
              text: 'Working', icon: Icons.format_list_numbered_rounded),
          const SizedBox(height: AppSpacing.xs),
          for (var i = 0; i < steps.length && i < _revealed; i++)
            _StepCard(
              index: i + 1,
              step: steps[i],
              isLast: i == steps.length - 1 || i == _revealed - 1,
            ),
          if (!_allStepsShown)
            Padding(
              padding: const EdgeInsets.only(left: 40, bottom: AppSpacing.sm),
              child: OutlinedButton.icon(
                onPressed: () => setState(() => _revealed++),
                icon: const Icon(Icons.visibility_outlined, size: 18),
                label: Text('Try it, then reveal step ${_revealed + 1}'),
              ),
            ),
        ],
        if (widget.solution.finalAnswer != null) ...[
          const SizedBox(height: AppSpacing.xs),
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 250),
            crossFadeState: _answerShown
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            firstChild: SizedBox(
              width: double.infinity,
              child: TextButton.icon(
                onPressed: _allStepsShown
                    ? () => setState(() => _answerShown = true)
                    : null,
                icon: const Icon(Icons.lock_outline_rounded, size: 18),
                label: Text(_allStepsShown
                    ? 'Check your answer'
                    : 'Final answer unlocks after all steps'),
              ),
            ),
            secondChild: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.08),
                borderRadius: AppRadius.mdAll,
                border: Border.all(
                    color: AppColors.success.withValues(alpha: 0.35)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _Label(
                    text: 'Final answer',
                    icon: Icons.check_circle_outline_rounded,
                    color: AppColors.success,
                  ),
                  const SizedBox(height: 6),
                  MathBlock(widget.solution.finalAnswer!,
                      style: theme.textTheme.bodyLarge
                          ?.copyWith(color: scheme.onSurface)),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _Label extends StatelessWidget {
  const _Label({required this.text, required this.icon, this.color});

  final String text;
  final IconData icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = color ?? theme.colorScheme.primary;
    return Row(
      children: [
        Icon(icon, size: 16, color: c),
        const SizedBox(width: 6),
        Text(text.toUpperCase(),
            style: theme.textTheme.labelSmall
                ?.copyWith(color: c, letterSpacing: 0.8)),
      ],
    );
  }
}

class _StepCard extends StatelessWidget {
  const _StepCard({
    required this.index,
    required this.step,
    required this.isLast,
  });

  final int index;
  final SolutionStep step;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    // A Stack (rather than IntrinsicHeight) draws the timeline connector,
    // because maths widgets contain scroll views that cannot report
    // intrinsic sizes.
    return Stack(
      children: [
        if (!isLast)
          Positioned(
            left: 12,
            top: 30,
            bottom: 4,
            child: Container(
              width: 2,
              color: scheme.primary.withValues(alpha: 0.2),
            ),
          ),
        Positioned(
          left: 0,
          top: 0,
          child: Container(
            width: 26,
            height: 26,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: scheme.primary,
              shape: BoxShape.circle,
            ),
            child: Text('$index',
                style: theme.textTheme.labelMedium
                    ?.copyWith(color: scheme.onPrimary)),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(left: 40, bottom: AppSpacing.md),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (step.title != null)
                  MathText(step.title!, style: theme.textTheme.titleSmall),
                if (step.rule != null) ...[
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: scheme.secondaryContainer,
                      borderRadius: AppRadius.smAll,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.rule_rounded,
                            size: 14, color: scheme.onSecondaryContainer),
                        const SizedBox(width: 6),
                        Flexible(
                          child: MathText(
                            step.rule!,
                            style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSecondaryContainer,
                                fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                if (step.expression != null) ...[
                  const SizedBox(height: 6),
                  MathBlock(step.expression!,
                      alignment: Alignment.centerLeft,
                      style: theme.textTheme.bodyLarge),
                ],
                if (step.explanation.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  MathText(step.explanation,
                      style: theme.textTheme.bodyMedium
                          ?.copyWith(color: scheme.onSurfaceVariant)),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
