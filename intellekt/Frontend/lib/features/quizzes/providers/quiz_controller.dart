import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../data/models/quiz_models.dart';

/// `GET /topics/{id}/questions`, disposed when the quiz closes.
final quizQuestionsProvider =
    FutureProvider.autoDispose.family<List<QuizQuestion>, int>((ref, topicId) {
  return ref.watch(quizRepositoryProvider).getQuestions(topicId);
});

class QuizState {
  const QuizState({
    this.answers = const {},
    this.currentIndex = 0,
    this.isSubmitting = false,
    this.submitError,
  });

  /// question id -> chosen option key
  final Map<int, String> answers;
  final int currentIndex;
  final bool isSubmitting;
  final Object? submitError;

  QuizState copyWith({
    Map<int, String>? answers,
    int? currentIndex,
    bool? isSubmitting,
    Object? submitError,
    bool clearError = false,
  }) =>
      QuizState(
        answers: answers ?? this.answers,
        currentIndex: currentIndex ?? this.currentIndex,
        isSubmitting: isSubmitting ?? this.isSubmitting,
        submitError: clearError ? null : (submitError ?? this.submitError),
      );
}

/// Answer selection, navigation and submission for one topic's quiz.
class QuizController extends AutoDisposeFamilyNotifier<QuizState, int> {
  @override
  QuizState build(int topicId) => const QuizState();

  void select(int questionId, String optionKey) {
    if (state.isSubmitting) return;
    state = state.copyWith(
      answers: {...state.answers, questionId: optionKey},
      clearError: true,
    );
  }

  void goTo(int index, int total) {
    if (total == 0) return;
    state = state.copyWith(currentIndex: index.clamp(0, total - 1));
  }

  /// `POST /quizzes/submit`. Returns null on failure (error kept in state).
  Future<QuizResult?> submit() async {
    if (state.isSubmitting) return null;
    state = state.copyWith(isSubmitting: true, clearError: true);
    try {
      final result = await ref.read(quizRepositoryProvider).submit(
            topicId: arg,
            answers: state.answers,
          );
      state = state.copyWith(isSubmitting: false);
      return result;
    } catch (error) {
      state = state.copyWith(isSubmitting: false, submitError: error);
      return null;
    }
  }
}

final quizControllerProvider = NotifierProvider.autoDispose
    .family<QuizController, QuizState, int>(QuizController.new);
