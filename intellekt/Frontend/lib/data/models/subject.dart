import '../../core/utils/json_parsing.dart';

/// `GET /subjects` item: `{"id": 1, "name": "...", "description": "..."}`
class Subject {
  const Subject({
    required this.id,
    required this.name,
    this.description,
  });

  final int id;
  final String name;
  final String? description;

  factory Subject.fromJson(Map<String, dynamic> json) => Subject(
        id: Json.requireInt(json, 'id'),
        name: Json.requireString(json, 'name'),
        description: Json.stringOrNull(json, 'description'),
      );

  @override
  bool operator ==(Object other) => other is Subject && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
