import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/errors/app_exception.dart';
import '../../../data/models/quiz_models.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_dialogs.dart';
import '../../../shared/widgets/math_text.dart';
import '../../../shared/widgets/pills.dart';
import '../../../shared/widgets/responsive_body.dart';
import '../../../shared/widgets/state_views.dart';
import '../../curriculum/providers/curriculum_providers.dart';
import '../../progress/providers/progress_providers.dart';
import '../providers/quiz_controller.dart';
import '../widgets/quiz_widgets.dart';
import 'quiz_result_screen.dart';

/// Practice quiz for a topic: `GET /topics/{id}/questions` then
/// `POST /quizzes/submit`.
class QuizScreen extends ConsumerWidget {
  const QuizScreen({super.key, required this.subjectId, required this.topicId});

  final int subjectId;
  final int topicId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final questions = ref.watch(quizQuestionsProvider(topicId));
    final topicName = ref
        .watch(topicByIdProvider((subjectId: subjectId, topicId: topicId)))
        .valueOrNull
        ?.name;

    return questions.when(
      skipLoadingOnRefresh: false,
      data: (list) => _QuizBody(
        subjectId: subjectId,
        topicId: topicId,
        topicName: topicName,
        questions: list,
      ),
      loading: () => Scaffold(
        appBar: AppBar(title: Text(topicName ?? 'Practice quiz')),
        body: const LoadingView(message: 'Loading questions…'),
      ),
      error: (error, _) => Scaffold(
        appBar: AppBar(title: Text(topicName ?? 'Practice quiz')),
        body: ErrorStateView(
          error: error,
          onRetry: () => ref.invalidate(quizQuestionsProvider(topicId)),
        ),
      ),
    );
  }
}

class _QuizBody extends ConsumerWidget {
  const _QuizBody({
    required this.subjectId,
    required this.topicId,
    required this.topicName,
    required this.questions,
  });

  final int subjectId;
  final int topicId;
  final String? topicName;
  final List<QuizQuestion> questions;

  Future<bool> _confirmLeave(BuildContext context) => showConfirmDialog(
        context,
        title: 'Leave quiz?',
        message: 'Your selected answers will be lost.',
        confirmLabel: 'Leave',
        cancelLabel: 'Stay',
        destructive: true,
        icon: Icons.logout_rounded,
      );

  Future<void> _submit(BuildContext context, WidgetRef ref) async {
    final state = ref.read(quizControllerProvider(topicId));
    final unanswered = questions.length - state.answers.length;
    if (unanswered > 0) {
      final ok = await showConfirmDialog(
        context,
        title: 'Submit with $unanswered unanswered?',
        message: 'Unanswered questions are marked incorrect.',
        confirmLabel: 'Submit',
        cancelLabel: 'Keep going',
        icon: Icons.help_outline_rounded,
      );
      if (!ok) return;
    }

    final result =
        await ref.read(quizControllerProvider(topicId).notifier).submit();
    if (result == null || !context.mounted) return;

    invalidateStudentData(ref);
    context.pushReplacement(
      Routes.quizResult(subjectId, topicId),
      extra: QuizResultArgs(
        result: result,
        questions: questions,
        answers: state.answers,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final title = topicName ?? 'Practice quiz';

    if (questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(title)),
        body: EmptyStateView(
          icon: Icons.quiz_outlined,
          title: 'No practice questions yet',
          message: 'This topic has no quiz questions on the server.',
          actionLabel: 'Back to topic',
          onAction: () => context.pop(),
        ),
      );
    }

    final state = ref.watch(quizControllerProvider(topicId));
    final controller = ref.read(quizControllerProvider(topicId).notifier);
    final index = state.currentIndex.clamp(0, questions.length - 1);
    final question = questions[index];
    final isLast = index == questions.length - 1;
    final answeredCount = state.answers.length;

    return PopScope(
      canPop: answeredCount == 0 || state.isSubmitting,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await _confirmLeave(context) && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: 'Close quiz',
            icon: const Icon(Icons.close_rounded),
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          title: Text(title, overflow: TextOverflow.ellipsis),
        ),
        body: ResponsiveBody(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                    AppSpacing.page, 0, AppSpacing.page, AppSpacing.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text('Question ${index + 1} of ${questions.length}',
                            style: theme.textTheme.labelLarge),
                        const Spacer(),
                        Text('$answeredCount answered',
                            style: theme.textTheme.bodySmall),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    AppProgressBar(value: (index + 1) / questions.length),
                    const SizedBox(height: AppSpacing.sm),
                    QuestionPalette(
                      questions: questions,
                      answers: state.answers,
                      currentIndex: index,
                      onSelect: (i) => controller.goTo(i, questions.length),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  transitionBuilder: (child, anim) => FadeTransition(
                    opacity: anim,
                    child: SlideTransition(
                      position: Tween(
                              begin: const Offset(0.04, 0), end: Offset.zero)
                          .animate(anim),
                      child: child,
                    ),
                  ),
                  child: ListView(
                    key: ValueKey(question.id),
                    padding: const EdgeInsets.fromLTRB(AppSpacing.page,
                        AppSpacing.xs, AppSpacing.page, AppSpacing.lg),
                    children: [
                      AppCard(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            DifficultyPill(question.difficulty),
                            const SizedBox(height: AppSpacing.sm),
                            MathText(question.question,
                                style: theme.textTheme.titleMedium
                                    ?.copyWith(height: 1.45)),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      for (final option in question.options)
                        Padding(
                          padding:
                              const EdgeInsets.only(bottom: AppSpacing.sm),
                          child: OptionTile(
                            option: option,
                            selected: state.answers[question.id] == option.key,
                            onTap: state.isSubmitting
                                ? null
                                : () => controller.select(
                                    question.id, option.key),
                          ),
                        ),
                      if (state.submitError != null) ...[
                        const SizedBox(height: AppSpacing.xs),
                        _SubmitError(error: state.submitError!),
                      ],
                    ],
                  ),
                ),
              ),
              _QuizNavBar(
                canGoBack: index > 0,
                isLast: isLast,
                isSubmitting: state.isSubmitting,
                onBack: () => controller.goTo(index - 1, questions.length),
                onNext: () => controller.goTo(index + 1, questions.length),
                onSubmit: () => _submit(context, ref),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SubmitError extends StatelessWidget {
  const _SubmitError({required this.error});

  final Object error;

  @override
  Widget build(BuildContext context) {
    final e = asAppException(error);
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: scheme.error.withValues(alpha: 0.08),
        borderRadius: AppRadius.mdAll,
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline_rounded, color: scheme.error, size: 20),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text('${e.title}. ${e.message}',
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: scheme.error)),
          ),
        ],
      ),
    );
  }
}

class _QuizNavBar extends StatelessWidget {
  const _QuizNavBar({
    required this.canGoBack,
    required this.isLast,
    required this.isSubmitting,
    required this.onBack,
    required this.onNext,
    required this.onSubmit,
  });

  final bool canGoBack;
  final bool isLast;
  final bool isSubmitting;
  final VoidCallback onBack;
  final VoidCallback onNext;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(top: BorderSide(color: scheme.outline)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.sm),
          child: Row(
            children: [
              Expanded(
                child: SecondaryButton(
                  label: 'Previous',
                  icon: Icons.arrow_back_rounded,
                  onPressed: canGoBack && !isSubmitting ? onBack : null,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: isLast
                    ? PrimaryButton(
                        label: 'Submit',
                        icon: Icons.check_rounded,
                        isLoading: isSubmitting,
                        onPressed: onSubmit,
                      )
                    : PrimaryButton(
                        label: 'Next',
                        icon: Icons.arrow_forward_rounded,
                        onPressed: onNext,
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
