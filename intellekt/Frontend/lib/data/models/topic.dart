import '../../core/utils/json_parsing.dart';

/// `GET /subjects/{subject_id}/topics` item:
/// `{"id": 1, "name": "...", "description": "...", "difficulty": "Beginner"}`
///
/// The backend response does not include `subject_id`, so the repository
/// attaches it from the request path. There is no "unit" level in the
/// backend schema (Subject -> Topic only).
class Topic {
  const Topic({
    required this.id,
    required this.subjectId,
    required this.name,
    this.description,
    this.difficulty = 'Beginner',
  });

  final int id;
  final int subjectId;
  final String name;
  final String? description;
  final String difficulty;

  factory Topic.fromJson(Map<String, dynamic> json, {required int subjectId}) =>
      Topic(
        id: Json.requireInt(json, 'id'),
        subjectId: subjectId,
        name: Json.requireString(json, 'name'),
        description: Json.stringOrNull(json, 'description'),
        difficulty: Json.stringOrNull(json, 'difficulty') ?? 'Beginner',
      );

  @override
  bool operator ==(Object other) => other is Topic && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

/// A topic together with its parent subject's name (for search results and
/// recommendation links).
class TopicWithSubject {
  const TopicWithSubject({required this.topic, required this.subjectName});

  final Topic topic;
  final String subjectName;
}
