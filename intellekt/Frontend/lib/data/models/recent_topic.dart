/// A topic the student opened on this device.
///
/// The backend has no "recently visited" or learning-history endpoint, so this
/// is recorded locally from real navigation events. It is never presented as
/// server-side data.
class RecentTopic {
  const RecentTopic({
    required this.subjectId,
    required this.subjectName,
    required this.topicId,
    required this.topicName,
    required this.difficulty,
    required this.visitedAt,
  });

  final int subjectId;
  final String subjectName;
  final int topicId;
  final String topicName;
  final String difficulty;
  final DateTime visitedAt;

  Map<String, dynamic> toJson() => {
        'subject_id': subjectId,
        'subject_name': subjectName,
        'topic_id': topicId,
        'topic_name': topicName,
        'difficulty': difficulty,
        'visited_at': visitedAt.toIso8601String(),
      };

  static RecentTopic? tryFromJson(Map<String, dynamic> json) {
    final subjectId = json['subject_id'];
    final topicId = json['topic_id'];
    final visited = DateTime.tryParse(json['visited_at']?.toString() ?? '');
    if (subjectId is! int || topicId is! int || visited == null) return null;
    return RecentTopic(
      subjectId: subjectId,
      subjectName: json['subject_name']?.toString() ?? '',
      topicId: topicId,
      topicName: json['topic_name']?.toString() ?? '',
      difficulty: json['difficulty']?.toString() ?? 'Beginner',
      visitedAt: visited,
    );
  }
}
