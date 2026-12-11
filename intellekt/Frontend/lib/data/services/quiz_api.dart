import '../../core/network/api_endpoints.dart';
import '../../core/network/dio_client.dart';
import '../../core/utils/json_parsing.dart';
import '../models/quiz_models.dart';

/// Quiz routes (Bearer).
class QuizApi {
  QuizApi(this._client);

  final ApiClient _client;

  /// `GET /topics/{id}/questions` -> `[{id, question, options, difficulty}]`;
  /// 404 "Topic not found".
  Future<List<QuizQuestion>> fetchQuestions(int topicId) async {
    final data = await _client.get(ApiEndpoints.topicQuestions(topicId));
    return Json.mapList(data, QuizQuestion.fromJson);
  }

  /// `POST /quizzes/submit` `{topic_id, answers: {"<question_id>": "A"}}`;
  /// 404 "Topic not found" / "No questions available for this topic".
  Future<QuizResult> submit(QuizSubmission submission) async {
    final data =
        await _client.post(ApiEndpoints.submitQuiz, body: submission.toJson());
    return QuizResult.fromJson(Json.asMap(data));
  }
}
