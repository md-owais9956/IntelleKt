import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/errors/app_exception.dart';
import '../../../data/models/subject.dart';
import '../../../data/models/topic.dart';
import '../../auth/providers/auth_controller.dart';

/// `GET /subjects`
final subjectsProvider = FutureProvider<List<Subject>>((ref) {
  ref.watch(sessionScopeProvider);
  return ref.watch(curriculumRepositoryProvider).getSubjects();
});

/// `GET /subjects/{id}/topics`
final topicsProvider = FutureProvider.family<List<Topic>, int>((ref, subjectId) {
  ref.watch(sessionScopeProvider);
  return ref.watch(curriculumRepositoryProvider).getTopics(subjectId);
});

/// A single subject, resolved from the cached subject list.
final subjectByIdProvider =
    FutureProvider.family<Subject, int>((ref, subjectId) async {
  final subjects = await ref.watch(subjectsProvider.future);
  for (final subject in subjects) {
    if (subject.id == subjectId) return subject;
  }
  throw const NotFoundException('Subject not found');
});

typedef TopicKey = ({int subjectId, int topicId});

/// A single topic, resolved from its subject's cached topic list
/// (the backend has no `GET /topics/{id}`).
final topicByIdProvider = FutureProvider.family<Topic, TopicKey>((ref, key) async {
  final topics = await ref.watch(topicsProvider(key.subjectId).future);
  for (final topic in topics) {
    if (topic.id == key.topicId) return topic;
  }
  throw const NotFoundException('Topic not found');
});

/// Every topic of every subject, reusing the per-subject caches.
final allTopicsProvider = FutureProvider<List<TopicWithSubject>>((ref) async {
  final subjects = await ref.watch(subjectsProvider.future);
  final lists = await Future.wait(subjects.map((subject) async {
    final topics = await ref.watch(topicsProvider(subject.id).future);
    return topics.map((t) => TopicWithSubject(topic: t, subjectName: subject.name));
  }));
  return lists.expand((e) => e).toList();
});

/// Looks up a topic by its exact name. Needed because
/// `/student/recommendations` and `/student/progress` return topic names only.
final topicByNameProvider =
    FutureProvider.family<TopicWithSubject?, String>((ref, name) async {
  final all = await ref.watch(allTopicsProvider.future);
  final needle = name.trim().toLowerCase();
  for (final item in all) {
    if (item.topic.name.trim().toLowerCase() == needle) return item;
  }
  return null;
});

/// Search text on the Explore screen.
final curriculumSearchQueryProvider = StateProvider<String>((ref) => '');

/// Search results across subjects and topics (client-side; the backend has no
/// search endpoint).
class CurriculumSearchResults {
  const CurriculumSearchResults({required this.subjects, required this.topics});

  final List<Subject> subjects;
  final List<TopicWithSubject> topics;

  bool get isEmpty => subjects.isEmpty && topics.isEmpty;
}

final curriculumSearchResultsProvider =
    FutureProvider<CurriculumSearchResults>((ref) async {
  final query = ref.watch(curriculumSearchQueryProvider).trim().toLowerCase();
  final subjects = await ref.watch(subjectsProvider.future);
  if (query.isEmpty) {
    return CurriculumSearchResults(subjects: subjects, topics: const []);
  }
  final topics = await ref.watch(allTopicsProvider.future);

  bool matches(String? text) => (text ?? '').toLowerCase().contains(query);

  return CurriculumSearchResults(
    subjects: subjects
        .where((s) => matches(s.name) || matches(s.description))
        .toList(),
    topics: topics
        .where((t) =>
            matches(t.topic.name) ||
            matches(t.topic.description) ||
            matches(t.topic.difficulty))
        .toList(),
  );
});
