import '../../core/network/api_endpoints.dart';
import '../../core/network/dio_client.dart';
import '../../core/utils/json_parsing.dart';
import '../models/student_models.dart';

/// Student analytics and gamification routes (Bearer).
class StudentApi {
  StudentApi(this._client);

  final ApiClient _client;

  /// `GET /student/dashboard`
  Future<DashboardSummary> fetchDashboard() async {
    final data = await _client.get(ApiEndpoints.dashboard);
    return DashboardSummary.fromJson(Json.asMap(data));
  }

  /// `GET /student/progress`
  Future<List<TopicProgress>> fetchProgress() async {
    final data = await _client.get(ApiEndpoints.progress);
    return Json.mapList(data, TopicProgress.fromJson);
  }

  /// `GET /student/recommendations`
  Future<List<Recommendation>> fetchRecommendations() async {
    final data = await _client.get(ApiEndpoints.recommendations);
    return Json.mapList(data, Recommendation.fromJson);
  }

  /// `GET /gamification/levels`
  Future<GamificationStatus> fetchLevels() async {
    final data = await _client.get(ApiEndpoints.levels);
    return GamificationStatus.fromJson(Json.asMap(data));
  }
}
