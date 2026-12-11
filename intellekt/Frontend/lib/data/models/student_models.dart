import '../../core/utils/json_parsing.dart';

/// `GET /student/dashboard`:
/// `{"student": "Demo Student", "total_xp": 35, "level": "Beginner",
///   "total_quiz_attempts": 1, "total_questions_answered": 3,
///   "correct_answers": 3, "overall_accuracy": 100.0}`
class DashboardSummary {
  const DashboardSummary({
    required this.studentName,
    required this.totalXp,
    required this.level,
    required this.totalQuizAttempts,
    required this.totalQuestionsAnswered,
    required this.correctAnswers,
    required this.overallAccuracy,
  });

  final String studentName;
  final int totalXp;
  final String level;
  final int totalQuizAttempts;
  final int totalQuestionsAnswered;
  final int correctAnswers;
  final double overallAccuracy;

  bool get hasActivity => totalQuizAttempts > 0;

  factory DashboardSummary.fromJson(Map<String, dynamic> json) =>
      DashboardSummary(
        studentName: Json.stringOrNull(json, 'student') ?? '',
        totalXp: Json.intOr(json, 'total_xp'),
        level: Json.stringOrNull(json, 'level') ?? '',
        totalQuizAttempts: Json.intOr(json, 'total_quiz_attempts'),
        totalQuestionsAnswered: Json.intOr(json, 'total_questions_answered'),
        correctAnswers: Json.intOr(json, 'correct_answers'),
        overallAccuracy: Json.doubleOr(json, 'overall_accuracy'),
      );
}

/// `GET /student/progress` item:
/// `{"topic": "Probability Fundamentals", "attempts": 1, "correct_answers": 3, "best_score": 100.0}`
///
/// The backend identifies the topic by name only (no id).
class TopicProgress {
  const TopicProgress({
    required this.topicName,
    required this.attempts,
    required this.correctAnswers,
    required this.bestScore,
  });

  final String topicName;
  final int attempts;
  final int correctAnswers;
  final double bestScore;

  factory TopicProgress.fromJson(Map<String, dynamic> json) => TopicProgress(
        topicName: Json.stringOrNull(json, 'topic') ?? 'Unknown',
        attempts: Json.intOr(json, 'attempts'),
        correctAnswers: Json.intOr(json, 'correct_answers'),
        bestScore: Json.doubleOr(json, 'best_score'),
      );
}

/// `GET /student/recommendations` item:
/// `{"topic": "Bayes Theorem", "recommendation": "Start learning", "reason": "No previous attempts recorded"}`
class Recommendation {
  const Recommendation({
    required this.topicName,
    required this.recommendation,
    required this.reason,
  });

  final String topicName;
  final String recommendation;
  final String reason;

  factory Recommendation.fromJson(Map<String, dynamic> json) => Recommendation(
        topicName: Json.stringOrNull(json, 'topic') ?? 'Unknown',
        recommendation: Json.stringOrNull(json, 'recommendation') ?? '',
        reason: Json.stringOrNull(json, 'reason') ?? '',
      );

  /// Rough priority so "Revise foundations" shows before "Try advanced".
  /// Derived only from the backend's own recommendation strings.
  int get priority {
    switch (recommendation.toLowerCase()) {
      case 'revise foundations':
        return 0;
      case 'practice more questions':
        return 1;
      case 'start learning':
        return 2;
      case 'continue to the next stage':
        return 3;
      case 'try advanced questions':
        return 4;
      default:
        return 5;
    }
  }
}

/// One level in `GET /gamification/levels`: `{"name": "Explorer", "xp_required": 100}`
class GamificationLevel {
  const GamificationLevel({required this.name, required this.xpRequired});

  final String name;
  final int xpRequired;

  factory GamificationLevel.fromJson(Map<String, dynamic> json) =>
      GamificationLevel(
        name: Json.requireString(json, 'name'),
        xpRequired: Json.intOr(json, 'xp_required'),
      );
}

/// `GET /gamification/levels`:
/// `{"current_xp": 35, "current_level": "Beginner", "levels": [...]}`
class GamificationStatus {
  const GamificationStatus({
    required this.currentXp,
    required this.currentLevel,
    required this.levels,
  });

  final int currentXp;
  final String currentLevel;
  final List<GamificationLevel> levels;

  factory GamificationStatus.fromJson(Map<String, dynamic> json) {
    final levels = Json.mapList(json['levels'], GamificationLevel.fromJson)
      ..sort((a, b) => a.xpRequired.compareTo(b.xpRequired));
    return GamificationStatus(
      currentXp: Json.intOr(json, 'current_xp'),
      currentLevel: Json.stringOrNull(json, 'current_level') ?? '',
      levels: levels,
    );
  }

  /// The next level above the current XP, or null at the top level.
  GamificationLevel? get nextLevel {
    for (final level in levels) {
      if (level.xpRequired > currentXp) return level;
    }
    return null;
  }

  /// XP threshold of the current level.
  int get currentLevelFloor {
    var floor = 0;
    for (final level in levels) {
      if (level.xpRequired <= currentXp) floor = level.xpRequired;
    }
    return floor;
  }

  /// 0..1 progress from the current level's threshold to the next one.
  double get progressToNext {
    final next = nextLevel;
    if (next == null) return 1;
    final span = next.xpRequired - currentLevelFloor;
    if (span <= 0) return 1;
    return ((currentXp - currentLevelFloor) / span).clamp(0.0, 1.0);
  }

  int get xpToNext => (nextLevel?.xpRequired ?? currentXp) - currentXp;
}
