import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/config/app_config.dart';
import '../core/network/auth_interceptor.dart';
import '../core/network/dio_client.dart';
import '../core/storage/preferences_store.dart';
import '../core/storage/session_storage.dart';
import '../data/repositories/auth_repository.dart';
import '../data/repositories/curriculum_repository.dart';
import '../data/repositories/quiz_repository.dart';
import '../data/repositories/recent_topics_repository.dart';
import '../data/repositories/student_repository.dart';
import '../data/services/ai_assistant_service.dart';
import '../data/services/auth_api.dart';
import '../data/services/curriculum_api.dart';
import '../data/services/quiz_api.dart';
import '../data/services/student_api.dart';
import '../data/services/topic_content_service.dart';
import '../features/auth/providers/auth_controller.dart';

// ---------------------------------------------------------------------------
// Dependency graph. UI code reads repositories / services only through these
// providers, so any layer can be swapped (e.g. in tests) with an override.
// ---------------------------------------------------------------------------

/// Overridden in main() with the loaded instance.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('sharedPreferencesProvider not overridden'),
);

final preferencesStoreProvider = Provider<PreferencesStore>(
  (ref) => PreferencesStore(ref.watch(sharedPreferencesProvider)),
);

final sessionStorageProvider = Provider<SessionStorage>((ref) => SessionStorage());

/// Effective backend URL (saved override > --dart-define > emulator default).
class BaseUrlNotifier extends Notifier<String> {
  @override
  String build() =>
      ref.watch(preferencesStoreProvider).baseUrlOverride ??
      AppConfig.defaultBaseUrl;

  Future<void> setOverride(String? url) async {
    final normalised = url == null ? null : AppConfig.normaliseBaseUrl(url);
    await ref.read(preferencesStoreProvider).setBaseUrlOverride(normalised);
    state = normalised ?? AppConfig.defaultBaseUrl;
  }

  bool get isOverridden =>
      ref.read(preferencesStoreProvider).baseUrlOverride != null;
}

final baseUrlProvider =
    NotifierProvider<BaseUrlNotifier, String>(BaseUrlNotifier.new);

/// Rebuilt whenever the base URL changes.
final dioProvider = Provider<Dio>((ref) {
  final dio = buildDio(
    baseUrl: ref.watch(baseUrlProvider),
    interceptors: [
      AuthInterceptor(
        sessionStorage: ref.watch(sessionStorageProvider),
        // Read lazily to avoid a construction-time dependency cycle.
        onSessionExpired: () =>
            ref.read(authControllerProvider.notifier).onSessionExpired(),
      ),
    ],
  );
  ref.onDispose(dio.close);
  return dio;
});

final apiClientProvider = Provider<ApiClient>(
  (ref) => ApiClient(ref.watch(dioProvider)),
);

// Services ------------------------------------------------------------------

final authApiProvider =
    Provider<AuthApi>((ref) => AuthApi(ref.watch(apiClientProvider)));

final curriculumApiProvider = Provider<CurriculumApi>(
    (ref) => CurriculumApi(ref.watch(apiClientProvider)));

final quizApiProvider =
    Provider<QuizApi>((ref) => QuizApi(ref.watch(apiClientProvider)));

final studentApiProvider =
    Provider<StudentApi>((ref) => StudentApi(ref.watch(apiClientProvider)));

/// Swap for a real implementation when the backend adds an AI endpoint.
final aiAssistantServiceProvider = Provider<AiAssistantService>(
  (ref) => const PendingAiAssistantService(),
);

/// Swap for a real implementation when the backend adds topic content.
final topicContentServiceProvider = Provider<TopicContentService>(
  (ref) => const PendingTopicContentService(),
);

// Repositories --------------------------------------------------------------

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(
    authApi: ref.watch(authApiProvider),
    studentApi: ref.watch(studentApiProvider),
    sessionStorage: ref.watch(sessionStorageProvider),
  ),
);

final curriculumRepositoryProvider = Provider<CurriculumRepository>(
  (ref) => CurriculumRepository(ref.watch(curriculumApiProvider)),
);

final quizRepositoryProvider = Provider<QuizRepository>(
  (ref) => QuizRepository(ref.watch(quizApiProvider)),
);

final studentRepositoryProvider = Provider<StudentRepository>(
  (ref) => StudentRepository(ref.watch(studentApiProvider)),
);

final recentTopicsRepositoryProvider = Provider<RecentTopicsRepository>(
  (ref) => RecentTopicsRepository(ref.watch(preferencesStoreProvider)),
);
