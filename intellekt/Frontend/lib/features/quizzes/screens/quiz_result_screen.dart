import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/quiz_models.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/math_text.dart';
import '../../../shared/widgets/pending_integration_card.dart';
import '../../../shared/widgets/responsive_body.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/stat_tile.dart';
import '../../../shared/widgets/state_views.dart';
import '../widgets/quiz_widgets.dart';

/// Passed from QuizScreen to the result route.
class QuizResultArgs {
  const QuizResultArgs({
    required this.result,
    required this.questions,
    required this.answers,
  });

  final QuizResult result;
  final List<QuizQuestion> questions;
  final Map<int, String> answers;
}

/// Shows exactly what `POST /quizzes/submit` returned. The backend reports
/// totals only, so per-question right/wrong marks and explanations are not
/// shown (no data is guessed).
class QuizResultScreen extends StatelessWidget {
  const QuizResultScreen({
    super.key,
    required this.subjectId,
    required this.topicId,
    required this.result,
  });

  final int subjectId;
  final int topicId;
  final QuizResultArgs? result;

  void _backToTopic(BuildContext context) =>
      context.go(Routes.topic(subjectId, topicId));

  @override
  Widget build(BuildContext context) {
    final args = result;
    if (args == null) {
      // E.g. the app was restored on this route without the in-memory result.
      return Scaffold(
        appBar: AppBar(),
        body: EmptyStateView(
          icon: Icons.assignment_turned_in_outlined,
          title: 'Result not available',
          message: 'Your attempt was saved. Open Progress to see your scores.',
          actionLabel: 'Back to topic',
          onAction: () => _backToTopic(context),
        ),
      );
    }

    final r = args.result;
    final theme = Theme.of(context);
    final color = AppColors.forScore(r.score);
    final headline = r.score >= 90
        ? 'Excellent work'
        : r.score >= 70
            ? 'Good job'
            : r.score >= 40
                ? 'Keep practising'
                : 'Let\'s revise this topic';

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(r.topicName.isEmpty ? 'Quiz result' : r.topicName,
            overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            tooltip: 'Close',
            icon: const Icon(Icons.close_rounded),
            onPressed: () => _backToTopic(context),
          ),
        ],
      ),
      body: ResponsiveBody(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.page, AppSpacing.md, AppSpacing.page, AppSpacing.xxl),
          children: [
            Center(child: ScoreRing(score: r.score, color: color)),
            const SizedBox(height: AppSpacing.lg),
            Text(headline,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall),
            const SizedBox(height: 4),
            Text(
              '${r.correctAnswers} of ${r.totalQuestions} correct',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpacing.xl),
            StatGrid(tiles: [
              StatTile(
                icon: Icons.bolt_rounded,
                value: '+${r.xpEarned}',
                label: 'XP earned',
                color: AppColors.warning,
              ),
              StatTile(
                icon: Icons.stars_rounded,
                value: '${r.totalXp}',
                label: 'Total XP',
                color: AppColors.violet,
              ),
              StatTile(
                icon: Icons.military_tech_outlined,
                value: r.level.isEmpty ? '—' : r.level,
                label: 'Current level',
              ),
              StatTile(
                icon: Icons.emoji_events_outlined,
                value: Formatters.percent(r.bestTopicScore),
                label: 'Best on this topic · ${r.topicAttempts} '
                    '${r.topicAttempts == 1 ? 'attempt' : 'attempts'}',
                color: AppColors.success,
              ),
            ]),
            const SizedBox(height: AppSpacing.xl),
            Row(
              children: [
                Expanded(
                  child: SecondaryButton(
                    label: 'Retry quiz',
                    icon: Icons.replay_rounded,
                    onPressed: () => context
                        .pushReplacement(Routes.quiz(subjectId, topicId)),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: PrimaryButton(
                    label: 'Back to topic',
                    onPressed: () => _backToTopic(context),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xxl),
            const SectionHeader(title: 'Your answers'),
            const PendingIntegrationCard(
              dense: true,
              icon: Icons.fact_check_outlined,
              title: 'Per-question feedback not available',
              message: 'The server returns your total score only. Correct / '
                  'incorrect marks and explanations for each question will '
                  'appear once the backend provides them.',
            ),
            const SizedBox(height: AppSpacing.md),
            for (var i = 0; i < args.questions.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: _AnswerReview(
                  number: i + 1,
                  question: args.questions[i],
                  chosenKey: args.answers[args.questions[i].id],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _AnswerReview extends StatelessWidget {
  const _AnswerReview({
    required this.number,
    required this.question,
    required this.chosenKey,
  });

  final int number;
  final QuizQuestion question;
  final String? chosenKey;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    QuizOption? chosen;
    for (final o in question.options) {
      if (o.key == chosenKey) chosen = o;
    }

    return AppCard(
      elevated: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Question $number', style: theme.textTheme.labelMedium),
          const SizedBox(height: 4),
          MathText(question.question, style: theme.textTheme.bodyMedium),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Icon(
                chosen == null
                    ? Icons.remove_circle_outline_rounded
                    : Icons.radio_button_checked_rounded,
                size: 18,
                color: chosen == null ? scheme.onSurfaceVariant : scheme.primary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: chosen == null
                    ? Text('Not answered', style: theme.textTheme.bodySmall)
                    : MathText('Your answer: ${chosen.key}. ${chosen.text}',
                        style: theme.textTheme.bodyMedium
                            ?.copyWith(fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
