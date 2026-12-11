import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../data/models/student_models.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/pills.dart';
import '../../curriculum/providers/curriculum_providers.dart';

/// Visual treatment for each backend recommendation type.
({IconData icon, Color color}) recommendationStyle(Recommendation r) {
  switch (r.recommendation.toLowerCase()) {
    case 'revise foundations':
      return (icon: Icons.restart_alt_rounded, color: AppColors.error);
    case 'practice more questions':
      return (icon: Icons.fitness_center_rounded, color: AppColors.warning);
    case 'start learning':
      return (icon: Icons.play_circle_outline_rounded, color: AppColors.indigo);
    case 'continue to the next stage':
      return (icon: Icons.trending_up_rounded, color: AppColors.success);
    case 'try advanced questions':
      return (icon: Icons.rocket_launch_outlined, color: AppColors.violet);
    default:
      return (icon: Icons.lightbulb_outline_rounded, color: AppColors.info);
  }
}

/// A recommendation row. The backend gives only the topic name, so the topic
/// is matched against the curriculum to make it tappable.
class RecommendationTile extends ConsumerWidget {
  const RecommendationTile({super.key, required this.recommendation});

  final Recommendation recommendation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final style = recommendationStyle(recommendation);
    final match =
        ref.watch(topicByNameProvider(recommendation.topicName)).valueOrNull;

    return AppCard(
      onTap: match == null
          ? null
          : () => context.go(Routes.topic(match.topic.subjectId, match.topic.id)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: style.color.withValues(alpha: 0.1),
              borderRadius: AppRadius.mdAll,
            ),
            child: Icon(style.icon, color: style.color, size: 22),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(recommendation.topicName,
                    style: theme.textTheme.titleSmall,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis),
                if (match != null)
                  Text(match.subjectName,
                      style: theme.textTheme.labelSmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                const SizedBox(height: 6),
                StatusPill(
                    label: recommendation.recommendation, color: style.color),
                const SizedBox(height: 6),
                Text(recommendation.reason, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
          if (match != null)
            Icon(Icons.chevron_right_rounded,
                color: theme.colorScheme.onSurfaceVariant),
        ],
      ),
    );
  }
}
