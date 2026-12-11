import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../data/models/student_models.dart';
import '../../auth/providers/auth_controller.dart';

/// `GET /student/dashboard`. Also keeps the cached student name in sync.
final dashboardSummaryProvider = FutureProvider<DashboardSummary>((ref) async {
  ref.watch(sessionScopeProvider);
  final summary = await ref.watch(studentRepositoryProvider).getDashboard();
  if (summary.studentName.isNotEmpty) {
    ref.read(authControllerProvider.notifier).syncName(summary.studentName);
  }
  return summary;
});

/// `GET /student/progress`
final topicProgressProvider = FutureProvider<List<TopicProgress>>((ref) {
  ref.watch(sessionScopeProvider);
  return ref.watch(studentRepositoryProvider).getProgress();
});

/// `GET /student/recommendations` (sorted by backend recommendation type).
final recommendationsProvider = FutureProvider<List<Recommendation>>((ref) {
  ref.watch(sessionScopeProvider);
  return ref.watch(studentRepositoryProvider).getRecommendations();
});

/// `GET /gamification/levels`
final gamificationProvider = FutureProvider<GamificationStatus>((ref) {
  ref.watch(sessionScopeProvider);
  return ref.watch(studentRepositoryProvider).getLevels();
});

/// Call after anything that changes server-side progress (quiz submission).
void invalidateStudentData(WidgetRef ref) {
  ref.invalidate(dashboardSummaryProvider);
  ref.invalidate(topicProgressProvider);
  ref.invalidate(recommendationsProvider);
  ref.invalidate(gamificationProvider);
}
