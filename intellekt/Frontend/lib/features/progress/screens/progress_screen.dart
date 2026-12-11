import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/student_models.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_dialogs.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/responsive_body.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/stat_tile.dart';
import '../../../shared/widgets/state_views.dart';
import '../../curriculum/providers/curriculum_providers.dart';
import '../../learning/providers/learning_providers.dart';
import '../providers/progress_providers.dart';
import '../widgets/level_progress_card.dart';
import '../widgets/topic_score_chart.dart';

/// Learning progress from `/student/dashboard`, `/student/progress` and
/// `/gamification/levels`. Charts only render when real records exist.
class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  Future<void> _refresh(WidgetRef ref) async {
    invalidateStudentData(ref);
    try {
      await ref.read(dashboardSummaryProvider.future);
    } catch (_) {
      // Rendered by the error views.
    }
  }

  Future<void> _openTopicByName(
      BuildContext context, WidgetRef ref, String name) async {
    try {
      final match = await ref.read(topicByNameProvider(name).future);
      if (!context.mounted) return;
      if (match == null) {
        showAppSnackBar(context, 'This topic is no longer in the curriculum.',
            error: true);
        return;
      }
      context.go(Routes.topic(match.topic.subjectId, match.topic.id));
    } catch (_) {
      if (context.mounted) {
        showAppSnackBar(context, 'Could not open this topic.', error: true);
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final dashboard = ref.watch(dashboardSummaryProvider);
    final levels = ref.watch(gamificationProvider);
    final progress = ref.watch(topicProgressProvider);
    final recentCount = ref.watch(recentTopicsProvider).length;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: () => _refresh(ref),
          child: ResponsiveBody(
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.lg,
                  AppSpacing.page, AppSpacing.xxl),
              children: [
                Text('Progress', style: theme.textTheme.headlineMedium),
                const SizedBox(height: 4),
                Text('Your quiz performance and level.',
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                const SizedBox(height: AppSpacing.lg),
                AsyncValueView(
                  value: levels,
                  compactError: true,
                  onRetry: () => ref.invalidate(gamificationProvider),
                  loading: const SkeletonList(count: 1, itemHeight: 150),
                  data: (s) => LevelProgressCard(status: s, showLadder: true),
                ),
                const SizedBox(height: AppSpacing.xl),
                const SectionHeader(title: 'Overview'),
                AsyncValueView(
                  value: dashboard,
                  compactError: true,
                  onRetry: () => ref.invalidate(dashboardSummaryProvider),
                  loading: const SkeletonList(count: 2, itemHeight: 110),
                  data: (d) => _Overview(summary: d, recentCount: recentCount),
                ),
                const SizedBox(height: AppSpacing.xl),
                const SectionHeader(
                  title: 'Topic performance',
                  subtitle: 'Best score per topic',
                ),
                AsyncValueView(
                  value: progress,
                  compactError: true,
                  onRetry: () => ref.invalidate(topicProgressProvider),
                  loading: const SkeletonList(count: 3, itemHeight: 70),
                  data: (records) => records.isEmpty
                      ? EmptyStateView(
                          compact: true,
                          icon: Icons.insights_outlined,
                          title: 'No quiz attempts yet',
                          message: 'Take a practice quiz on any topic and '
                              'your scores will appear here.',
                          actionLabel: 'Explore topics',
                          onAction: () => context.go(Routes.explore),
                        )
                      : TopicScoreChart(
                          records: records,
                          onTapTopic: (name) =>
                              _openTopicByName(context, ref, name),
                        ),
                ),
                const SizedBox(height: AppSpacing.xl),
                AppCard(
                  onTap: () => context.go(Routes.recommendations),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppColors.violet.withValues(alpha: 0.1),
                          borderRadius: AppRadius.mdAll,
                        ),
                        child: const Icon(Icons.recommend_outlined,
                            color: AppColors.violet),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('What to study next',
                                style: theme.textTheme.titleSmall),
                            Text('Recommendations based on your scores',
                                style: theme.textTheme.bodySmall),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Overview extends StatelessWidget {
  const _Overview({required this.summary, required this.recentCount});

  final DashboardSummary summary;
  final int recentCount;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        StatGrid(tiles: [
          StatTile(
            icon: Icons.assignment_turned_in_outlined,
            value: '${summary.totalQuizAttempts}',
            label: 'Quiz attempts',
          ),
          StatTile(
            icon: Icons.help_outline_rounded,
            value: '${summary.totalQuestionsAnswered}',
            label: 'Questions answered',
            color: AppColors.info,
          ),
          StatTile(
            icon: Icons.check_circle_outline_rounded,
            value: '${summary.correctAnswers}',
            label: 'Correct answers',
            color: AppColors.success,
          ),
          StatTile(
            icon: Icons.track_changes_rounded,
            value: summary.hasActivity
                ? Formatters.percent(summary.overallAccuracy)
                : '—',
            label: 'Overall accuracy',
            color: summary.hasActivity
                ? AppColors.forScore(summary.overallAccuracy)
                : AppColors.textMuted,
          ),
        ]),
        const SizedBox(height: AppSpacing.sm),
        Text(
          recentCount == 0
              ? 'No topics opened on this device yet.'
              : '$recentCount ${recentCount == 1 ? 'topic' : 'topics'} opened on this device recently.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
