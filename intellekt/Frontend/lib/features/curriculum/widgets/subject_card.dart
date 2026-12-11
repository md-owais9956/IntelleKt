import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_spacing.dart';
import '../../../data/models/subject.dart';
import '../../../shared/widgets/app_card.dart';
import '../providers/curriculum_providers.dart';
import 'subject_visuals.dart';

/// Subject list item. The topic count comes from the real topics endpoint and
/// is only shown once loaded.
class SubjectCard extends ConsumerWidget {
  const SubjectCard({super.key, required this.subject, required this.onTap});

  final Subject subject;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final topicCount = ref.watch(topicsProvider(subject.id)).valueOrNull?.length;

    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          SubjectIconBadge(name: subject.name, size: 52),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  subject.name,
                  style: theme.textTheme.titleMedium,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (subject.description != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subject.description!,
                    style: theme.textTheme.bodySmall,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                if (topicCount != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    '$topicCount ${topicCount == 1 ? 'topic' : 'topics'}',
                    style: theme.textTheme.labelMedium
                        ?.copyWith(color: theme.colorScheme.primary),
                  ),
                ],
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded,
              color: theme.colorScheme.onSurfaceVariant),
        ],
      ),
    );
  }
}
