import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../data/models/assistant_models.dart';
import '../../../data/models/subject.dart';
import '../../../data/models/topic.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/math_text.dart';
import '../../../shared/widgets/pills.dart';
import '../../../shared/widgets/responsive_body.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/state_views.dart';
import '../../ai_assistant/providers/assistant_controller.dart';
import '../../curriculum/providers/curriculum_providers.dart';
import '../providers/learning_providers.dart';
import '../widgets/topic_content_sections.dart';

/// Topic Learning screen: overview from the backend, learning content
/// (pending backend), related topics, practice quiz and "Ask a doubt".
class TopicLearningScreen extends ConsumerStatefulWidget {
  const TopicLearningScreen({
    super.key,
    required this.subjectId,
    required this.topicId,
  });

  final int subjectId;
  final int topicId;

  @override
  ConsumerState<TopicLearningScreen> createState() =>
      _TopicLearningScreenState();
}

class _TopicLearningScreenState extends ConsumerState<TopicLearningScreen> {
  bool _visitRecorded = false;

  TopicKey get _key => (subjectId: widget.subjectId, topicId: widget.topicId);

  void _recordVisitOnce(Subject subject, Topic topic) {
    if (_visitRecorded) return;
    _visitRecorded = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref
          .read(recentTopicsProvider.notifier)
          .recordVisit(subject: subject, topic: topic);
    });
  }

  void _askDoubt(Subject subject, Topic topic) {
    ref.read(assistantContextProvider.notifier).setContext(AssistantContext(
          subjectId: subject.id,
          subjectName: subject.name,
          topicId: topic.id,
          topicName: topic.name,
        ));
    context.go(Routes.assistant);
  }

  @override
  Widget build(BuildContext context) {
    final topic = ref.watch(topicByIdProvider(_key));
    final subject = ref.watch(subjectByIdProvider(widget.subjectId));

    final loadedTopic = topic.valueOrNull;
    final loadedSubject = subject.valueOrNull;
    if (loadedTopic != null && loadedSubject != null) {
      _recordVisitOnce(loadedSubject, loadedTopic);
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(loadedTopic?.name ?? 'Topic',
            overflow: TextOverflow.ellipsis),
      ),
      body: AsyncValueView(
        value: topic,
        onRetry: () => ref.invalidate(topicsProvider(widget.subjectId)),
        data: (t) => ResponsiveBody(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.page, AppSpacing.xs, AppSpacing.page, AppSpacing.xxl),
            children: [
              _TopicHeader(topic: t, subjectName: loadedSubject?.name),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: PrimaryButton(
                      label: 'Practice quiz',
                      icon: Icons.quiz_outlined,
                      onPressed: () =>
                          context.push(Routes.quiz(widget.subjectId, t.id)),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: SecondaryButton(
                      label: 'Ask a doubt',
                      icon: Icons.auto_awesome_outlined,
                      onPressed: loadedSubject == null
                          ? null
                          : () => _askDoubt(loadedSubject, t),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              const SectionHeader(title: 'Learn'),
              ref.watch(topicContentProvider(_key)).when(
                    data: (content) => TopicContentSections(content: content),
                    loading: () => const SkeletonList(count: 2),
                    error: (e, _) => TopicContentPending(error: e),
                  ),
              const SizedBox(height: AppSpacing.xl),
              _RelatedTopics(topicKey: _key),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopicHeader extends StatelessWidget {
  const _TopicHeader({required this.topic, this.subjectName});

  final Topic topic;
  final String? subjectName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (subjectName != null)
            Text(subjectName!.toUpperCase(),
                style: theme.textTheme.labelSmall
                    ?.copyWith(color: scheme.primary, letterSpacing: 0.8)),
          const SizedBox(height: 4),
          Text(topic.name, style: theme.textTheme.headlineSmall),
          const SizedBox(height: AppSpacing.sm),
          DifficultyPill(topic.difficulty),
          if (topic.description != null) ...[
            const SizedBox(height: AppSpacing.md),
            MathText(
              topic.description!,
              style: theme.textTheme.bodyLarge
                  ?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ],
      ),
    );
  }
}

class _RelatedTopics extends ConsumerWidget {
  const _RelatedTopics({required this.topicKey});

  final TopicKey topicKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final related = ref.watch(relatedTopicsProvider(topicKey));
    final topics = related.valueOrNull;
    if (topics == null || topics.isEmpty) return const SizedBox.shrink();

    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(
            title: 'Related topics', subtitle: 'From the same subject'),
        SizedBox(
          height: 112,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: topics.length,
            separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.sm),
            itemBuilder: (context, i) {
              final t = topics[i];
              return SizedBox(
                width: 210,
                child: AppCard(
                  elevated: false,
                  onTap: () => context.go(Routes.topic(t.subjectId, t.id)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(t.name,
                          style: theme.textTheme.titleSmall,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis),
                      const Spacer(),
                      DifficultyPill(t.difficulty),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
