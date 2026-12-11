import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_spacing.dart';
import '../../../data/models/assistant_models.dart';
import '../../../data/models/subject.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/pills.dart';
import '../../../shared/widgets/state_views.dart';
import '../../curriculum/providers/curriculum_providers.dart';
import '../../curriculum/widgets/subject_visuals.dart';
import '../providers/assistant_controller.dart';

/// Context chip + mode selector shown above the conversation.
class AssistantToolbar extends ConsumerWidget {
  const AssistantToolbar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final assistantContext = ref.watch(assistantContextProvider);
    final mode = ref.watch(assistantModeProvider);

    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.page, 0, AppSpacing.page, AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Material(
            color: scheme.surface,
            shape: RoundedRectangleBorder(
              borderRadius: AppRadius.mdAll,
              side: BorderSide(color: scheme.outline),
            ),
            child: InkWell(
              borderRadius: AppRadius.mdAll,
              onTap: () => showContextPicker(context),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                child: Row(
                  children: [
                    Icon(Icons.bookmark_outline_rounded,
                        size: 18, color: scheme.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Context', style: theme.textTheme.labelSmall),
                          Text(
                            assistantContext.isEmpty
                                ? 'Choose a subject and topic'
                                : assistantContext.label,
                            style: theme.textTheme.titleSmall,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    if (!assistantContext.isEmpty)
                      IconButton(
                        tooltip: 'Clear context',
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(Icons.close_rounded, size: 18),
                        onPressed: () =>
                            ref.read(assistantContextProvider.notifier).clear(),
                      )
                    else
                      Icon(Icons.expand_more_rounded,
                          color: scheme.onSurfaceVariant),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<AssistantMode>(
              showSelectedIcon: false,
              style: SegmentedButton.styleFrom(
                visualDensity: VisualDensity.compact,
                selectedBackgroundColor: scheme.primaryContainer,
                selectedForegroundColor: scheme.onPrimaryContainer,
                side: BorderSide(color: scheme.outline),
              ),
              segments: const [
                ButtonSegment(
                  value: AssistantMode.hint,
                  icon: Icon(Icons.lightbulb_outline_rounded, size: 18),
                  label: Text('Hint'),
                ),
                ButtonSegment(
                  value: AssistantMode.stepByStep,
                  icon: Icon(Icons.format_list_numbered_rounded, size: 18),
                  label: Text('Steps'),
                ),
                ButtonSegment(
                  value: AssistantMode.concept,
                  icon: Icon(Icons.school_outlined, size: 18),
                  label: Text('Concept'),
                ),
              ],
              selected: {mode},
              onSelectionChanged: (s) =>
                  ref.read(assistantModeProvider.notifier).state = s.first,
            ),
          ),
          const SizedBox(height: 6),
          Text(mode.description, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}

/// Bottom sheet: pick a subject, then a topic (real curriculum data).
Future<void> showContextPicker(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
    ),
    builder: (_) => const _ContextPickerSheet(),
  );
}

class _ContextPickerSheet extends ConsumerStatefulWidget {
  const _ContextPickerSheet();

  @override
  ConsumerState<_ContextPickerSheet> createState() =>
      _ContextPickerSheetState();
}

class _ContextPickerSheetState extends ConsumerState<_ContextPickerSheet> {
  Subject? _subject;

  void _choose(AssistantContext ctx) {
    ref.read(assistantContextProvider.notifier).setContext(ctx);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final height = MediaQuery.sizeOf(context).height * 0.7;

    return SizedBox(
      height: height,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.xs, 0, AppSpacing.page, AppSpacing.sm),
            child: Row(
              children: [
                if (_subject != null)
                  IconButton(
                    tooltip: 'Back to subjects',
                    icon: const Icon(Icons.arrow_back_rounded),
                    onPressed: () => setState(() => _subject = null),
                  )
                else
                  const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    _subject == null ? 'Choose a subject' : _subject!.name,
                    style: theme.textTheme.titleLarge,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _subject == null ? _subjectList() : _topicList(_subject!),
          ),
        ],
      ),
    );
  }

  Widget _subjectList() {
    return AsyncValueView(
      value: ref.watch(subjectsProvider),
      onRetry: () => ref.invalidate(subjectsProvider),
      data: (subjects) => subjects.isEmpty
          ? const EmptyStateView(
              icon: Icons.library_books_outlined,
              title: 'No subjects',
              message: 'The server has no subjects yet.',
              compact: true,
            )
          : ListView.builder(
              itemCount: subjects.length,
              itemBuilder: (context, i) {
                final s = subjects[i];
                return ListTile(
                  leading: SubjectIconBadge(name: s.name, size: 40),
                  title: Text(s.name),
                  subtitle: s.description == null
                      ? null
                      : Text(s.description!,
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => setState(() => _subject = s),
                );
              },
            ),
    );
  }

  Widget _topicList(Subject subject) {
    return AsyncValueView(
      value: ref.watch(topicsProvider(subject.id)),
      onRetry: () => ref.invalidate(topicsProvider(subject.id)),
      data: (topics) => ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.select_all_rounded),
            title: const Text('Whole subject'),
            subtitle: const Text('Ask without a specific topic'),
            onTap: () => _choose(AssistantContext(
              subjectId: subject.id,
              subjectName: subject.name,
            )),
          ),
          const Divider(),
          for (final t in topics)
            ListTile(
              title: Text(t.name),
              subtitle: t.description == null
                  ? null
                  : Text(t.description!,
                      maxLines: 1, overflow: TextOverflow.ellipsis),
              trailing: DifficultyPill(t.difficulty),
              onTap: () => _choose(AssistantContext(
                subjectId: subject.id,
                subjectName: subject.name,
                topicId: t.id,
                topicName: t.name,
              )),
            ),
        ],
      ),
    );
  }
}
