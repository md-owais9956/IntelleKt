import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/responsive_body.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/state_views.dart';
import '../providers/curriculum_providers.dart';
import '../widgets/subject_card.dart';
import '../widgets/topic_tile.dart';

/// Curriculum Explorer root: subject list with search across subjects/topics.
class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  late final TextEditingController _searchController = TextEditingController(
    text: ref.read(curriculumSearchQueryProvider),
  );

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    ref.invalidate(subjectsProvider);
    ref.invalidate(topicsProvider);
    try {
      await ref.read(subjectsProvider.future);
    } catch (_) {
      // The error state is rendered by AsyncValueView.
    }
  }

  void _setQuery(String value) =>
      ref.read(curriculumSearchQueryProvider.notifier).state = value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final query = ref.watch(curriculumSearchQueryProvider);
    final results = ref.watch(curriculumSearchResultsProvider);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: _refresh,
          child: ResponsiveBody(
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                      AppSpacing.page, AppSpacing.lg, AppSpacing.page, 0),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Explore', style: theme.textTheme.headlineMedium),
                        const SizedBox(height: 4),
                        Text('Browse subjects and topics from your curriculum.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant)),
                        const SizedBox(height: AppSpacing.md),
                        TextField(
                          controller: _searchController,
                          onChanged: _setQuery,
                          textInputAction: TextInputAction.search,
                          decoration: InputDecoration(
                            hintText: 'Search subjects or topics',
                            prefixIcon: const Icon(Icons.search_rounded),
                            suffixIcon: query.isEmpty
                                ? null
                                : IconButton(
                                    tooltip: 'Clear search',
                                    icon: const Icon(Icons.close_rounded),
                                    onPressed: () {
                                      _searchController.clear();
                                      _setQuery('');
                                    },
                                  ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                      AppSpacing.page, 0, AppSpacing.page, AppSpacing.xxl),
                  sliver: SliverToBoxAdapter(
                    child: AsyncValueView(
                      value: results,
                      onRetry: _refresh,
                      loading: const SkeletonList(count: 4),
                      data: (data) => query.trim().isEmpty
                          ? _SubjectList(results: data)
                          : _SearchResults(results: data, query: query),
                    ),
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

class _SubjectList extends StatelessWidget {
  const _SubjectList({required this.results});

  final CurriculumSearchResults results;

  @override
  Widget build(BuildContext context) {
    if (results.subjects.isEmpty) {
      return const EmptyStateView(
        icon: Icons.library_books_outlined,
        title: 'No subjects yet',
        message: 'The server has no subjects configured. Subjects added by '
            'your instructors will appear here.',
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Subjects',
          subtitle: '${results.subjects.length} available',
        ),
        for (final subject in results.subjects)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: SubjectCard(
              subject: subject,
              onTap: () => context.go(Routes.subject(subject.id)),
            ),
          ),
      ],
    );
  }
}

class _SearchResults extends StatelessWidget {
  const _SearchResults({required this.results, required this.query});

  final CurriculumSearchResults results;
  final String query;

  @override
  Widget build(BuildContext context) {
    if (results.isEmpty) {
      return EmptyStateView(
        icon: Icons.search_off_rounded,
        title: 'No matches',
        message: 'Nothing in the curriculum matches "$query". '
            'Try a shorter or different term.',
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (results.subjects.isNotEmpty) ...[
          const SectionHeader(title: 'Subjects'),
          for (final subject in results.subjects)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: SubjectCard(
                subject: subject,
                onTap: () => context.go(Routes.subject(subject.id)),
              ),
            ),
          const SizedBox(height: AppSpacing.md),
        ],
        if (results.topics.isNotEmpty) ...[
          SectionHeader(
              title: 'Topics', subtitle: '${results.topics.length} found'),
          for (final item in results.topics)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: TopicTile(
                topic: item.topic,
                subjectName: item.subjectName,
                onTap: () => context.go(
                    Routes.topic(item.topic.subjectId, item.topic.id)),
              ),
            ),
        ],
      ],
    );
  }
}
