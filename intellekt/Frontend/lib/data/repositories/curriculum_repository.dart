import '../../core/errors/app_exception.dart';
import '../models/subject.dart';
import '../models/topic.dart';
import '../services/curriculum_api.dart';

/// Curriculum data access. Caching is handled by Riverpod providers.
class CurriculumRepository {
  CurriculumRepository(this._api);

  final CurriculumApi _api;

  Future<List<Subject>> getSubjects() => _api.fetchSubjects();

  Future<List<Topic>> getTopics(int subjectId) => _api.fetchTopics(subjectId);

  /// There is no `GET /topics/{id}` route, so a single topic is resolved
  /// from its subject's topic list.
  Future<Topic> getTopic({required int subjectId, required int topicId}) async {
    final topics = await getTopics(subjectId);
    for (final topic in topics) {
      if (topic.id == topicId) return topic;
    }
    throw const NotFoundException('Topic not found');
  }

  /// Every topic in every subject. Used for search and for linking
  /// recommendations / progress rows (which the backend identifies by topic
  /// name only) back to navigable topics.
  Future<List<TopicWithSubject>> getAllTopics() async {
    final subjects = await getSubjects();
    final lists = await Future.wait(
      subjects.map((subject) async {
        final topics = await getTopics(subject.id);
        return topics
            .map((t) => TopicWithSubject(topic: t, subjectName: subject.name))
            .toList();
      }),
    );
    return lists.expand((list) => list).toList();
  }
}
