import '../models/quiz_models.dart';
import '../services/quiz_api.dart';

class QuizRepository {
  QuizRepository(this._api);

  final QuizApi _api;

  Future<List<QuizQuestion>> getQuestions(int topicId) =>
      _api.fetchQuestions(topicId);

  Future<QuizResult> submit({
    required int topicId,
    required Map<int, String> answers,
  }) =>
      _api.submit(QuizSubmission(topicId: topicId, answers: answers));
}
