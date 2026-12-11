import 'package:flutter/material.dart';

import '../../../app/theme/app_spacing.dart';
import '../../../core/errors/app_exception.dart';
import '../../../data/models/topic_content.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/math_text.dart';
import '../../../shared/widgets/pending_integration_card.dart';
import '../../../shared/widgets/state_views.dart';

/// The four learning sections of a topic.
enum TopicSection {
  definitions('Definitions', Icons.menu_book_outlined),
  formulas('Important formulas', Icons.functions_rounded),
  theorems('Theorems', Icons.verified_outlined),
  examples('Worked examples', Icons.edit_note_rounded);

  const TopicSection(this.title, this.icon);

  final String title;
  final IconData icon;

  List<ContentBlock> of(TopicContent content) => switch (this) {
        TopicSection.definitions => content.definitions,
        TopicSection.formulas => content.formulas,
        TopicSection.theorems => content.theorems,
        TopicSection.examples => content.examples,
      };
}

/// Renders loaded topic content with proper maths typesetting.
class TopicContentSections extends StatelessWidget {
  const TopicContentSections({super.key, required this.content});

  final TopicContent content;

  @override
  Widget build(BuildContext context) {
    if (content.isEmpty) {
      return const EmptyStateView(
        icon: Icons.article_outlined,
        title: 'No learning content yet',
        message: 'Definitions and examples for this topic have not been added.',
        compact: true,
      );
    }
    return Column(
      children: [
        for (final section in TopicSection.values)
          if (section.of(content).isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: _SectionCard(section: section, blocks: section.of(content)),
            ),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.section, required this.blocks});

  final TopicSection section;
  final List<ContentBlock> blocks;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return AppCard(
      padding: EdgeInsets.zero,
      child: Theme(
        data: theme.copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: section == TopicSection.definitions ||
              section == TopicSection.formulas,
          tilePadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          childrenPadding: const EdgeInsets.fromLTRB(
              AppSpacing.md, 0, AppSpacing.md, AppSpacing.md),
          shape: const RoundedRectangleBorder(),
          leading: Icon(section.icon, color: scheme.primary),
          title: Text(section.title, style: theme.textTheme.titleMedium),
          subtitle: Text('${blocks.length} item${blocks.length == 1 ? '' : 's'}',
              style: theme.textTheme.bodySmall),
          children: [
            for (var i = 0; i < blocks.length; i++) ...[
              if (i > 0) const Divider(height: AppSpacing.xl),
              _ContentBlockView(block: blocks[i]),
            ],
          ],
        ),
      ),
    );
  }
}

class _ContentBlockView extends StatelessWidget {
  const _ContentBlockView({required this.block});

  final ContentBlock block;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (block.title.isNotEmpty)
          Text(block.title, style: theme.textTheme.titleSmall),
        if (block.latex != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
                vertical: AppSpacing.sm, horizontal: AppSpacing.sm),
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer.withValues(alpha: 0.5),
              borderRadius: AppRadius.mdAll,
            ),
            child: MathBlock(block.latex!, style: theme.textTheme.bodyLarge),
          ),
        ],
        if (block.body != null) ...[
          const SizedBox(height: AppSpacing.xs),
          MathText(block.body!, style: theme.textTheme.bodyMedium),
        ],
      ],
    );
  }
}

/// Shown while the backend has no topic-content endpoint: lists what the
/// screen will contain, without any sample content.
class TopicContentPending extends StatelessWidget {
  const TopicContentPending({super.key, required this.error});

  final Object error;

  @override
  Widget build(BuildContext context) {
    final appError = asAppException(error);
    if (appError is! FeatureNotAvailableException) {
      return ErrorStateView(error: appError, compact: true);
    }
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PendingIntegrationCard(title: appError.title, message: appError.message),
        const SizedBox(height: AppSpacing.md),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            for (final section in TopicSection.values)
              Chip(
                avatar: Icon(section.icon,
                    size: 16, color: theme.colorScheme.onSurfaceVariant),
                label: Text(section.title),
              ),
          ],
        ),
      ],
    );
  }
}
