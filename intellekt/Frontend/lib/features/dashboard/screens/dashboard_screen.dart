import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/student_models.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/responsive_body.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/stat_tile.dart';
import '../../../shared/widgets/state_views.dart';
import '../../auth/providers/auth_controller.dart';
import '../../curriculum/providers/curriculum_providers.dart';
import '../../curriculum/widgets/subject_card.dart';
import '../../learning/providers/learning_providers.dart';
import '../../progress/providers/progress_providers.dart';
import '../../progress/widgets/level_progress_card.dart';
import '../../recommendations/widgets/recommendation_tile.dart';
import '../widgets/dashboard_cards.dart';
import '../widgets/dashboard_header.dart';

/// Student dashboard. Every number shown comes from the backend; "Continue
/// learning" and "Recently visited" come from this device's own history.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  Future<void> _refresh(WidgetRef ref) async {
    invalidateStudentData(ref);
    ref.invalidate(subjectsProvider);
    try {
      await Future.wait([
        ref.read(dashboardSummaryProvider.future),
        ref.read(subjectsProvider.future),
      ]);
    } catch (_) {
      // Sections render their own errors.
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(currentSessionProvider);
    final dashboard = ref.watch(dashboardSummaryProvider);
    final levels = ref.watch(gamificationProvider);
    final subjects = ref.watch(subjectsProvider);
    final recents = ref.watch(recentTopicsProvider);
    final recs = ref.watch(recommendationsProvider);

    final name = dashboard.valueOrNull?.studentName.isNotEmpty == true
        ? dashboard.valueOrNull!.studentName
        : session?.fullName;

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
                DashboardHeader(
                  fullName: name,
                  onAvatarTap: () => context.go(Routes.profile),
                ),
                const SizedBox(height: AppSpacing.lg),

                // Level & XP
                AsyncValueView(
                  value: levels,
                  compactError: true,
                  onRetry: () => ref.invalidate(gamificationProvider),
                  loading: const SkeletonList(count: 1, itemHeight: 130),
                  data: (s) => LevelProgressCard(
                    status: s,
                    onTap: () => context.go(Routes.progress),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                // Quiz stats
                AsyncValueView(
                  value: dashboard,
                  compactError: true,
                  onRetry: () => ref.invalidate(dashboardSummaryProvider),
                  loading: const SkeletonList(count: 1, itemHeight: 100),
                  data: (d) => _QuickStats(summary: d),
                ),
                const SizedBox(height: AppSpacing.md),

                AssistantShortcutCard(onTap: () => context.go(Routes.assistant)),
                const SizedBox(height: AppSpacing.sm),
                GamesShortcutCard(onTap: () => context.push(Routes.games)),
                const SizedBox(height: AppSpacing.xl),

                // Continue learning
                if (recents.isNotEmpty) ...[
                  const SectionHeader(title: 'Continue learning'),
                  ContinueLearningCard(
                    topic: recents.first,
                    onTap: () => context.go(Routes.topic(
                        recents.first.subjectId, recents.first.topicId)),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                ],

                // Subjects
                SectionHeader(
                  title: 'Subjects',
                  actionLabel: 'See all',
                  onAction: () => context.go(Routes.explore),
                ),
                AsyncValueView(
                  value: subjects,
                  compactError: true,
                  onRetry: () => ref.invalidate(subjectsProvider),
                  loading: const SkeletonList(count: 2),
                  data: (list) => list.isEmpty
                      ? const EmptyStateView(
                          compact: true,
                          icon: Icons.library_books_outlined,
                          title: 'No subjects yet',
                          message: 'Subjects will appear here once added on '
                              'the server.',
                        )
                      : Column(
                          children: [
                            for (final s in list.take(3))
                              Padding(
                                padding: const EdgeInsets.only(
                                    bottom: AppSpacing.sm),
                                child: SubjectCard(
                                  subject: s,
                                  onTap: () =>
                                      context.go(Routes.subject(s.id)),
                                ),
                              ),
                          ],
                        ),
                ),

                // Recently visited (beyond the "continue" item)
                if (recents.length > 1) ...[
                  const SizedBox(height: AppSpacing.lg),
                  const SectionHeader(
                    title: 'Recently visited',
                    subtitle: 'On this device',
                  ),
                  for (final t in recents.skip(1).take(4))
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                      child: RecentTopicRow(
                        topic: t,
                        onTap: () =>
                            context.go(Routes.topic(t.subjectId, t.topicId)),
                      ),
                    ),
                ],

                // Recommendations
                const SizedBox(height: AppSpacing.lg),
                SectionHeader(
                  title: 'Recommended for you',
                  actionLabel: 'See all',
                  onAction: () => context.go(Routes.recommendations),
                ),
                AsyncValueView(
                  value: recs,
                  compactError: true,
                  onRetry: () => ref.invalidate(recommendationsProvider),
                  loading: const SkeletonList(count: 2, itemHeight: 100),
                  data: (list) => list.isEmpty
                      ? const EmptyStateView(
                          compact: true,
                          icon: Icons.recommend_outlined,
                          title: 'Nothing to recommend yet',
                          message: 'Recommendations appear once topics exist '
                              'on the server.',
                        )
                      : Column(
                          children: [
                            for (final r in list.take(3))
                              Padding(
                                padding: const EdgeInsets.only(
                                    bottom: AppSpacing.sm),
                                child: RecommendationTile(recommendation: r),
                              ),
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

class _QuickStats extends StatelessWidget {
  const _QuickStats({required this.summary});

  final DashboardSummary summary;

  @override
  Widget build(BuildContext context) {
    if (!summary.hasActivity) {
      final theme = Theme.of(context);
      return AppCard(
        elevated: false,
        child: Row(
          children: [
            Icon(Icons.flag_outlined, color: theme.colorScheme.primary),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                'No quizzes taken yet. Open any topic and start a practice '
                'quiz to earn XP.',
                style: theme.textTheme.bodyMedium,
              ),
            ),
          ],
        ),
      );
    }
    return Row(
      children: [
        Expanded(
          child: StatTile(
            icon: Icons.assignment_turned_in_outlined,
            value: '${summary.totalQuizAttempts}',
            label: 'Quizzes taken',
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: StatTile(
            icon: Icons.check_circle_outline_rounded,
            value: '${summary.correctAnswers}/${summary.totalQuestionsAnswered}',
            label: 'Correct answers',
            color: AppColors.success,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: StatTile(
            icon: Icons.track_changes_rounded,
            value: Formatters.percent(summary.overallAccuracy),
            label: 'Accuracy',
            color: AppColors.forScore(summary.overallAccuracy),
          ),
        ),
      ],
    );
  }
}
