import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../data/models/recent_topic.dart';
import '../../../data/models/subject.dart';
import '../../../data/models/topic.dart';
import '../../../data/models/topic_content.dart';
import '../../auth/providers/auth_controller.dart';
import '../../curriculum/providers/curriculum_providers.dart';

/// Topics the student opened on this device, newest first.
class RecentTopicsNotifier extends Notifier<List<RecentTopic>> {
  @override
  List<RecentTopic> build() {
    final studentId = ref.watch(sessionScopeProvider);
    if (studentId == null) return const [];
    return ref.watch(recentTopicsRepositoryProvider).read(studentId);
  }

  Future<void> recordVisit({required Subject subject, required Topic topic}) async {
    final studentId = ref.read(sessionScopeProvider);
    if (studentId == null) return;
    state = await ref.read(recentTopicsRepositoryProvider).record(
          studentId,
          RecentTopic(
            subjectId: subject.id,
            subjectName: subject.name,
            topicId: topic.id,
            topicName: topic.name,
            difficulty: topic.difficulty,
            visitedAt: DateTime.now(),
          ),
        );
  }

  Future<void> clear() async {
    final studentId = ref.read(sessionScopeProvider);
    if (studentId == null) return;
    await ref.read(recentTopicsRepositoryProvider).clear(studentId);
    state = const [];
  }
}

final recentTopicsProvider =
    NotifierProvider<RecentTopicsNotifier, List<RecentTopic>>(
        RecentTopicsNotifier.new);

/// Rich content for a topic (definitions, formulas, theorems, examples).
/// Fails with FeatureNotAvailableException until the backend supports it.
final topicContentProvider =
    FutureProvider.family<TopicContent, TopicKey>((ref, key) {
  return ref.watch(topicContentServiceProvider).fetchContent(
        subjectId: key.subjectId,
        topicId: key.topicId,
      );
});

/// Other topics in the same subject.
final relatedTopicsProvider =
    FutureProvider.family<List<Topic>, TopicKey>((ref, key) async {
  final topics = await ref.watch(topicsProvider(key.subjectId).future);
  return topics.where((t) => t.id != key.topicId).toList();
});
