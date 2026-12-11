import 'dart:convert';

import '../../core/config/app_config.dart';
import '../../core/constants/storage_keys.dart';
import '../../core/storage/preferences_store.dart';
import '../models/recent_topic.dart';

/// On-device history of opened topics (per student).
class RecentTopicsRepository {
  RecentTopicsRepository(this._prefs);

  final PreferencesStore _prefs;

  List<RecentTopic> read(int studentId) {
    final raw = _prefs.getString(StorageKeys.recentTopics(studentId));
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map>()
          .map((m) => RecentTopic.tryFromJson(
              m.map((k, v) => MapEntry(k.toString(), v))))
          .whereType<RecentTopic>()
          .toList();
    } on FormatException {
      return const [];
    }
  }

  Future<List<RecentTopic>> record(int studentId, RecentTopic visit) async {
    final updated = [
      visit,
      ...read(studentId).where((t) => t.topicId != visit.topicId),
    ].take(AppConfig.maxRecentTopics).toList();
    await _prefs.setString(
      StorageKeys.recentTopics(studentId),
      jsonEncode(updated.map((t) => t.toJson()).toList()),
    );
    return updated;
  }

  Future<void> clear(int studentId) =>
      _prefs.remove(StorageKeys.recentTopics(studentId));
}
