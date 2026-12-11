import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/student_models.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/responsive_body.dart';

/// Horizontal bar chart of best score per topic (`GET /student/progress`).
/// Only rendered when there is at least one real progress record.
class TopicScoreChart extends StatelessWidget {
  const TopicScoreChart({super.key, required this.records, this.onTapTopic});

  final List<TopicProgress> records;
  final ValueChanged<String>? onTapTopic;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sorted = [...records]..sort((a, b) => b.bestScore.compareTo(a.bestScore));

    return AppCard(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.xs),
      child: Column(
        children: [
          for (final record in sorted)
            InkWell(
              borderRadius: AppRadius.smAll,
              onTap: onTapTopic == null ? null : () => onTapTopic!(record.topicName),
              child: Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(record.topicName,
                              style: theme.textTheme.titleSmall,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Text(
                          Formatters.percent(record.bestScore),
                          style: theme.textTheme.titleSmall?.copyWith(
                              color: AppColors.forScore(record.bestScore)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    AppProgressBar(
                      value: record.bestScore / 100,
                      color: AppColors.forScore(record.bestScore),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${record.attempts} ${record.attempts == 1 ? 'attempt' : 'attempts'}'
                      ' · ${record.correctAnswers} correct answers in total',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
