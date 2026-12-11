import '../../core/utils/json_parsing.dart';

/// One answer option, e.g. key "B", text "1/2".
class QuizOption {
  const QuizOption({required this.key, required this.text});

  final String key;
  final String text;
}

/// `GET /topics/{topic_id}/questions` item:
/// `{"id": 1, "question": "...", "options": {"A": "1/4", "B": "1/2", ...}, "difficulty": "Beginner"}`
///
/// The correct answer is deliberately not returned by the backend.
class QuizQuestion {
  const QuizQuestion({
    required this.id,
    required this.question,
    required this.options,
    this.difficulty = 'Beginner',
  });

  final int id;
  final String question;
  final List<QuizOption> options;
  final String difficulty;

  factory QuizQuestion.fromJson(Map<String, dynamic> json) {
    final optionsMap = Json.asMap(json['options']);
    final keys = optionsMap.keys.toList()..sort();
    return QuizQuestion(
      id: Json.requireInt(json, 'id'),
      question: Json.requireString(json, 'question'),
      options: [
        for (final key in keys)
          QuizOption(key: key, text: optionsMap[key]?.toString() ?? ''),
      ],
      difficulty: Json.stringOrNull(json, 'difficulty') ?? 'Beginner',
    );
  }
}

/// Body for `POST /quizzes/submit` (backend: QuizSubmission).
///
/// `answers` is `dict[int, str]` on the backend. JSON object keys are always
/// strings; Pydantic converts "3" back to 3.
class QuizSubmission {
  const QuizSubmission({required this.topicId, required this.answers});

  final int topicId;

  /// question id -> option key ("A", "B", ...)
  final Map<int, String> answers;

  Map<String, dynamic> toJson() => {
        'topic_id': topicId,
        'answers': answers.map((id, key) => MapEntry(id.toString(), key)),
      };
}

/// Response of `POST /quizzes/submit`.
///
/// Note: the backend returns totals only - it does not say which individual
/// questions were right or wrong, and it has no explanations.
class QuizResult {
  const QuizResult({
    required this.message,
    required this.topicName,
    required this.totalQuestions,
    required this.correctAnswers,
    required this.score,
    required this.xpEarned,
    required this.totalXp,
    required this.level,
    required this.topicAttempts,
    required this.bestTopicScore,
  });

  final String message;
  final String topicName;
  final int totalQuestions;
  final int correctAnswers;
  final double score;
  final int xpEarned;
  final int totalXp;
  final String level;
  final int topicAttempts;
  final double bestTopicScore;

  factory QuizResult.fromJson(Map<String, dynamic> json) => QuizResult(
        message: Json.stringOrNull(json, 'message') ?? 'Quiz submitted',
        topicName: Json.stringOrNull(json, 'topic') ?? '',
        totalQuestions: Json.intOr(json, 'total_questions'),
        correctAnswers: Json.intOr(json, 'correct_answers'),
        score: Json.doubleOr(json, 'score'),
        xpEarned: Json.intOr(json, 'xp_earned'),
        totalXp: Json.intOr(json, 'total_xp'),
        level: Json.stringOrNull(json, 'level') ?? '',
        topicAttempts: Json.intOr(json, 'topic_attempts'),
        bestTopicScore: Json.doubleOr(json, 'best_topic_score'),
      );
}
