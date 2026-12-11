import '../../core/network/api_endpoints.dart';
import '../../core/network/dio_client.dart';
import '../../core/utils/json_parsing.dart';
import '../models/subject.dart';
import '../models/topic.dart';

/// Curriculum routes (all require a Bearer token).
class CurriculumApi {
  CurriculumApi(this._client);

  final ApiClient _client;

  /// `GET /subjects` -> `[{id, name, description}]`
  Future<List<Subject>> fetchSubjects() async {
    final data = await _client.get(ApiEndpoints.subjects);
    return Json.mapList(data, Subject.fromJson);
  }

  /// `GET /subjects/{id}/topics` -> `[{id, name, description, difficulty}]`;
  /// 404 "Subject not found".
  Future<List<Topic>> fetchTopics(int subjectId) async {
    final data = await _client.get(ApiEndpoints.subjectTopics(subjectId));
    return Json.mapList(
        data, (json) => Topic.fromJson(json, subjectId: subjectId));
  }
}
