import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/responsive_body.dart';
import '../../../shared/widgets/state_views.dart';
import '../../progress/providers/progress_providers.dart';
import '../widgets/recommendation_tile.dart';

/// `GET /student/recommendations`: one entry per topic, based on the
/// student's best score, sorted with the most urgent first.
class RecommendationsScreen extends ConsumerWidget {
  const RecommendationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recs = ref.watch(recommendationsProvider);

    Future<void> refresh() async {
      ref.invalidate(recommendationsProvider);
      try {
        await ref.read(recommendationsProvider.future);
      } catch (_) {
        // Rendered by the error view.
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Recommended for you')),
      body: RefreshIndicator(
        onRefresh: refresh,
        child: ResponsiveBody(
          child: AsyncValueView(
            value: recs,
            onRetry: refresh,
            loading: const Padding(
              padding: EdgeInsets.all(AppSpacing.page),
              child: SkeletonList(count: 4, itemHeight: 110),
            ),
            data: (list) {
              if (list.isEmpty) {
                return ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    const SizedBox(height: AppSpacing.xxl),
                    EmptyStateView(
                      icon: Icons.recommend_outlined,
                      title: 'No recommendations',
                      message: 'There are no topics on the server to '
                          'recommend yet.',
                      actionLabel: 'Explore',
                      onAction: () => context.go(Routes.explore),
                    ),
                  ],
                );
              }
              return ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(AppSpacing.page,
                    AppSpacing.xs, AppSpacing.page, AppSpacing.xxl),
                itemCount: list.length,
                separatorBuilder: (_, __) =>
                    const SizedBox(height: AppSpacing.sm),
                itemBuilder: (context, i) =>
                    RecommendationTile(recommendation: list[i]),
              );
            },
          ),
        ),
      ),
    );
  }
}
