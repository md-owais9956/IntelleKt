import '../models/student_models.dart';
import '../services/student_api.dart';

class StudentRepository {
  StudentRepository(this._api);

  final StudentApi _api;

  Future<DashboardSummary> getDashboard() => _api.fetchDashboard();

  Future<List<TopicProgress>> getProgress() => _api.fetchProgress();

  Future<List<Recommendation>> getRecommendations() async {
    final items = await _api.fetchRecommendations();
    // Stable sort: keeps backend order within each priority bucket.
    final indexed = items.asMap().entries.toList()
      ..sort((a, b) {
        final byPriority = a.value.priority.compareTo(b.value.priority);
        return byPriority != 0 ? byPriority : a.key.compareTo(b.key);
      });
    return indexed.map((e) => e.value).toList();
  }

  Future<GamificationStatus> getLevels() => _api.fetchLevels();
}
