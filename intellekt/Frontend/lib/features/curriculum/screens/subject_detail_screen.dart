import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../data/models/subject.dart';
import '../../../data/models/topic.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/pending_integration_card.dart';
import '../../../shared/widgets/responsive_body.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/state_views.dart';
import '../providers/curriculum_providers.dart';
import '../widgets/subject_visuals.dart';
import '../widgets/topic_tile.dart';

/// Subject details and its topics.
///
/// The report's hierarchy is Subject -> Unit -> Topic, but the backend schema
/// has no units table, so topics are listed directly under the subject.
class SubjectDetailScreen extends ConsumerWidget {
  const SubjectDetailScreen({super.key, required this.subjectId});

  final int subjectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subject = ref.watch(subjectByIdProvider(subjectId));
    final topics = ref.watch(topicsProvider(subjectId));

    Future<void> refresh() async {
      ref.invalidate(topicsProvider(subjectId));
      try {
        await ref.read(topicsProvider(subjectId).future);
      } catch (_) {
        // The error state is rendered by AsyncValueView.
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(subject.valueOrNull?.name ?? 'Subject',
            overflow: TextOverflow.ellipsis),
      ),
      body: RefreshIndicator(
        onRefresh: refresh,
        child: ResponsiveBody(
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.page, AppSpacing.xs, AppSpacing.page, AppSpacing.xxl),
            children: [
              AsyncValueView(
                value: subject,
                compactError: true,
                onRetry: () => ref.invalidate(subjectsProvider),
                loading: const SkeletonList(count: 1, itemHeight: 120),
                data: (s) => _SubjectHeader(
                  subject: s,
                  topicCount: topics.valueOrNull?.length,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              AsyncValueView(
                value: topics,
                onRetry: refresh,
                loading: const SkeletonList(count: 4),
                data: (list) => _TopicList(subjectId: subjectId, topics: list),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SubjectHeader extends StatelessWidget {
  const _SubjectHeader({required this.subject, required this.topicCount});

  final Subject subject;
  final int? topicCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SubjectIconBadge(name: subject.name, size: 56),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(subject.name, style: theme.textTheme.headlineSmall),
              ),
            ],
          ),
          if (subject.description != null) ...[
            const SizedBox(height: AppSpacing.md),
            Text(subject.description!,
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          ],
          if (topicCount != null) ...[
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Icon(Icons.layers_outlined,
                    size: 18, color: theme.colorScheme.primary),
                const SizedBox(width: 6),
                Text(
                  '$topicCount ${topicCount == 1 ? 'topic' : 'topics'}',
                  style: theme.textTheme.labelLarge
                      ?.copyWith(color: theme.colorScheme.primary),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _TopicList extends StatelessWidget {
  const _TopicList({required this.subjectId, required this.topics});

  final int subjectId;
  final List<Topic> topics;

  @override
  Widget build(BuildContext context) {
    if (topics.isEmpty) {
      return const EmptyStateView(
        icon: Icons.topic_outlined,
        title: 'No topics yet',
        message: 'This subject has no topics on the server yet.',
        compact: true,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'Topics'),
        for (var i = 0; i < topics.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: TopicTile(
              topic: topics[i],
              index: i + 1,
              onTap: () => context.go(Routes.topic(subjectId, topics[i].id)),
            ),
          ),
        const SizedBox(height: AppSpacing.md),
        const PendingIntegrationCard(
          dense: true,
          icon: Icons.account_tree_outlined,
          title: 'Units not provided by the server',
          message: 'The curriculum is shown as Subject → Topic. Grouping by '
              'unit will appear once the backend adds units.',
        ),
      ],
    );
  }
}
