import '../../core/errors/app_exception.dart';
import '../models/topic_content.dart';

/// Integration boundary for rich topic content (definitions, formulas,
/// theorems, worked examples).
///
/// The backend `topics` table has only name, description and difficulty, and
/// no content route exists. Replace [PendingTopicContentService] with a real
/// implementation when one is added (see docs/BACKEND_INTEGRATION.md).
abstract interface class TopicContentService {
  bool get isAvailable;

  Future<TopicContent> fetchContent({
    required int subjectId,
    required int topicId,
  });
}

class PendingTopicContentService implements TopicContentService {
  const PendingTopicContentService();

  @override
  bool get isAvailable => false;

  @override
  Future<TopicContent> fetchContent({
    required int subjectId,
    required int topicId,
  }) async {
    throw const FeatureNotAvailableException(
      'Topic content',
      'Definitions, formulas, theorems and worked examples will appear here '
          'once the backend provides a topic-content endpoint.',
    );
  }
}
