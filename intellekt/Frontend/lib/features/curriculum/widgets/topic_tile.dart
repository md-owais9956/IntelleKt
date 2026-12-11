import 'package:flutter/material.dart';

import '../../../app/theme/app_spacing.dart';
import '../../../data/models/topic.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/pills.dart';

/// Topic list item with optional index number and subject caption.
class TopicTile extends StatelessWidget {
  const TopicTile({
    super.key,
    required this.topic,
    required this.onTap,
    this.index,
    this.subjectName,
  });

  final Topic topic;
  final VoidCallback onTap;
  final int? index;
  final String? subjectName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md, vertical: AppSpacing.sm + 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              borderRadius: AppRadius.smAll,
            ),
            child: index != null
                ? Text('$index',
                    style: theme.textTheme.titleSmall
                        ?.copyWith(color: scheme.onPrimaryContainer))
                : Icon(Icons.menu_book_rounded,
                    size: 18, color: scheme.onPrimaryContainer),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (subjectName != null)
                  Text(subjectName!,
                      style: theme.textTheme.labelSmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                Text(topic.name,
                    style: theme.textTheme.titleSmall,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis),
                if (topic.description != null) ...[
                  const SizedBox(height: 2),
                  Text(topic.description!,
                      style: theme.textTheme.bodySmall,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis),
                ],
                const SizedBox(height: AppSpacing.xs),
                DifficultyPill(topic.difficulty),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Icon(Icons.chevron_right_rounded,
                color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
