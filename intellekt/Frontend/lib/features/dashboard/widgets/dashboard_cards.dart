import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/recent_topic.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/pills.dart';
import '../../curriculum/widgets/subject_visuals.dart';

/// "Continue learning": the last topic opened on this device.
class ContinueLearningCard extends StatelessWidget {
  const ContinueLearningCard({
    super.key,
    required this.topic,
    required this.onTap,
  });

  final RecentTopic topic;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          SubjectIconBadge(name: topic.subjectName, size: 52),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(topic.subjectName,
                    style: theme.textTheme.labelSmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
                Text(topic.topicName,
                    style: theme.textTheme.titleMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis),
                const SizedBox(height: 4),
                Text('Opened ${Formatters.relativeTime(topic.visitedAt).toLowerCase()}',
                    style: theme.textTheme.bodySmall),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: scheme.primary,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.play_arrow_rounded, color: scheme.onPrimary),
          ),
        ],
      ),
    );
  }
}

/// Compact row for "Recently visited".
class RecentTopicRow extends StatelessWidget {
  const RecentTopicRow({super.key, required this.topic, required this.onTap});

  final RecentTopic topic;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      elevated: false,
      onTap: onTap,
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      child: Row(
        children: [
          Icon(Icons.history_rounded,
              size: 20, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(topic.topicName,
                    style: theme.textTheme.titleSmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
                Text(
                  '${topic.subjectName} · ${Formatters.relativeTime(topic.visitedAt)}',
                  style: theme.textTheme.bodySmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          DifficultyPill(topic.difficulty),
        ],
      ),
    );
  }
}

/// Entry point to the games section. Only navigates — the games themselves
/// are built separately.
class GamesShortcutCard extends StatelessWidget {
  const GamesShortcutCard({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return AppCard(
      onTap: onTap,
      elevated: false,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: scheme.secondaryContainer,
              borderRadius: AppRadius.mdAll,
            ),
            child: Icon(Icons.sports_esports_rounded,
                color: scheme.onSecondaryContainer),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Play games', style: theme.textTheme.titleMedium),
                const SizedBox(height: 2),
                Text('Practise maths with quick learning games.',
                    style: theme.textTheme.bodySmall),
              ],
            ),
          ),
          Icon(Icons.arrow_forward_rounded, color: scheme.onSurfaceVariant),
        ],
      ),
    );
  }
}

/// Entry point to the AI Mathematics Assistant.
class AssistantShortcutCard extends StatelessWidget {
  const AssistantShortcutCard({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return AppCard(
      onTap: onTap,
      color: scheme.primaryContainer,
      borderColor: scheme.primary.withValues(alpha: 0.18),
      elevated: false,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              gradient: AppColors.brandGradient,
              borderRadius: AppRadius.mdAll,
            ),
            child: const Icon(Icons.auto_awesome_rounded, color: Colors.white),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Stuck on a problem?',
                    style: theme.textTheme.titleMedium
                        ?.copyWith(color: scheme.onPrimaryContainer)),
                const SizedBox(height: 2),
                Text('Ask the Maths Assistant for a hint or a step-by-step walkthrough.',
                    style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onPrimaryContainer.withValues(alpha: 0.8))),
              ],
            ),
          ),
          Icon(Icons.arrow_forward_rounded, color: scheme.onPrimaryContainer),
        ],
      ),
    );
  }
}
