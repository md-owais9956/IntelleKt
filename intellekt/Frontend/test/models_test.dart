import 'package:flutter_test/flutter_test.dart';
import 'package:intellekt/core/errors/app_exception.dart';
import 'package:intellekt/data/models/auth_models.dart';
import 'package:intellekt/data/models/quiz_models.dart';
import 'package:intellekt/data/models/recent_topic.dart';
import 'package:intellekt/data/models/student_models.dart';
import 'package:intellekt/data/models/subject.dart';
import 'package:intellekt/data/models/topic.dart';

/// Fixtures are copied from the outputs recorded in
/// IntelleKt_backend_V1.ipynb, so these tests pin the app to the real
/// response shapes.
void main() {
  group('Auth models', () {
    test('parses login response', () {
      final r = LoginResponse.fromJson({
        'message': 'Login successful',
        'access_token': 'abc123',
        'token_type': 'bearer',
        'student_id': 5,
      });
      expect(r.accessToken, 'abc123');
      expect(r.tokenType, 'bearer');
      expect(r.studentId, 5);
    });

    test('parses register response', () {
      final r = RegisterResponse.fromJson({
        'message': 'Registration successful',
        'student_id': 5,
        'full_name': 'Demo Student',
      });
      expect(r.studentId, 5);
      expect(r.fullName, 'Demo Student');
    });

    test('register request uses backend field names', () {
      const req = RegisterRequest(
          fullName: 'A B', email: 'a@b.com', password: 'password1');
      expect(req.toJson(), {
        'full_name': 'A B',
        'email': 'a@b.com',
        'password': 'password1',
      });
    });

    test('missing token is an invalid response', () {
      expect(
        () => LoginResponse.fromJson({'student_id': 1}),
        throwsA(isA<InvalidResponseException>()),
      );
    });
  });

  group('Curriculum models', () {
    test('parses subject', () {
      final s = Subject.fromJson({
        'id': 1,
        'name': 'Engineering Mathematics',
        'description': 'Gamified learning for engineering mathematics',
      });
      expect(s.id, 1);
      expect(s.name, 'Engineering Mathematics');
    });

    test('parses topic and attaches subject id from the path', () {
      final t = Topic.fromJson({
        'id': 2,
        'name': 'Conditional Probability',
        'description': 'Probability under given conditions',
        'difficulty': 'Intermediate',
      }, subjectId: 1);
      expect(t.subjectId, 1);
      expect(t.difficulty, 'Intermediate');
    });

    test('null description is tolerated', () {
      final t = Topic.fromJson(
          {'id': 3, 'name': 'X', 'description': null, 'difficulty': 'Beginner'},
          subjectId: 1);
      expect(t.description, isNull);
    });
  });

  group('Quiz models', () {
    test('parses question with options sorted by key', () {
      final q = QuizQuestion.fromJson({
        'id': 1,
        'question':
            'What is the probability of getting a head when a fair coin is tossed?',
        'options': {'B': '1/2', 'A': '1/4', 'D': '1', 'C': '1/3'},
        'difficulty': 'Beginner',
      });
      expect(q.options.map((o) => o.key), ['A', 'B', 'C', 'D']);
      expect(q.options[1].text, '1/2');
    });

    test('submission sends question ids as string keys', () {
      const sub = QuizSubmission(topicId: 1, answers: {1: 'B', 2: 'A'});
      expect(sub.toJson(), {
        'topic_id': 1,
        'answers': {'1': 'B', '2': 'A'},
      });
    });

    test('parses quiz result', () {
      final r = QuizResult.fromJson({
        'message': 'Quiz submitted successfully',
        'student_id': 5,
        'topic': 'Probability Fundamentals',
        'total_questions': 3,
        'correct_answers': 3,
        'score': 100.0,
        'xp_earned': 35,
        'total_xp': 35,
        'level': 'Beginner',
        'topic_attempts': 1,
        'best_topic_score': 100.0,
      });
      expect(r.score, 100);
      expect(r.xpEarned, 35);
      expect(r.level, 'Beginner');
    });
  });

  group('Student models', () {
    test('parses dashboard', () {
      final d = DashboardSummary.fromJson({
        'student': 'Demo Student',
        'total_xp': 35,
        'level': 'Beginner',
        'total_quiz_attempts': 1,
        'total_questions_answered': 3,
        'correct_answers': 3,
        'overall_accuracy': 100.0,
      });
      expect(d.studentName, 'Demo Student');
      expect(d.hasActivity, isTrue);
    });

    test('accuracy sent as int 0 still parses', () {
      final d = DashboardSummary.fromJson({
        'student': 'New',
        'total_xp': 0,
        'level': 'Beginner',
        'total_quiz_attempts': 0,
        'total_questions_answered': 0,
        'correct_answers': 0,
        'overall_accuracy': 0,
      });
      expect(d.overallAccuracy, 0.0);
      expect(d.hasActivity, isFalse);
    });

    test('gamification progress to next level', () {
      final g = GamificationStatus.fromJson({
        'current_xp': 35,
        'current_level': 'Beginner',
        'levels': [
          {'name': 'Beginner', 'xp_required': 0},
          {'name': 'Explorer', 'xp_required': 100},
          {'name': 'Achiever', 'xp_required': 250},
        ],
      });
      expect(g.nextLevel?.name, 'Explorer');
      expect(g.xpToNext, 65);
      expect(g.progressToNext, closeTo(0.35, 1e-9));
    });

    test('top level reports full progress', () {
      final g = GamificationStatus.fromJson({
        'current_xp': 2500,
        'current_level': 'Master',
        'levels': [
          {'name': 'Beginner', 'xp_required': 0},
          {'name': 'Master', 'xp_required': 2000},
        ],
      });
      expect(g.nextLevel, isNull);
      expect(g.progressToNext, 1);
    });

    test('recommendation priority follows backend strings', () {
      final revise = Recommendation.fromJson({
        'topic': 'A',
        'recommendation': 'Revise foundations',
        'reason': 'Your best score is below 40%',
      });
      final advanced = Recommendation.fromJson({
        'topic': 'B',
        'recommendation': 'Try advanced questions',
        'reason': 'Your best score is at least 90%',
      });
      expect(revise.priority, lessThan(advanced.priority));
    });
  });

  test('recent topic round-trips through JSON', () {
    final t = RecentTopic(
      subjectId: 1,
      subjectName: 'Engineering Mathematics',
      topicId: 3,
      topicName: 'Bayes Theorem',
      difficulty: 'Intermediate',
      visitedAt: DateTime(2026, 12, 6, 10, 30),
    );
    final back = RecentTopic.tryFromJson(t.toJson());
    expect(back?.topicId, 3);
    expect(back?.visitedAt, t.visitedAt);
    expect(RecentTopic.tryFromJson({'topic_id': 'x'}), isNull);
  });
}
