import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/ai_assistant/screens/assistant_screen.dart';
import '../features/auth/providers/auth_controller.dart';
import '../features/auth/screens/login_screen.dart';
import '../features/auth/screens/register_screen.dart';
import '../features/auth/screens/splash_screen.dart';
import '../features/curriculum/screens/explore_screen.dart';
import '../features/curriculum/screens/subject_detail_screen.dart';
import '../features/dashboard/screens/dashboard_screen.dart';
import '../features/games/screens/games_screen.dart';
import '../features/learning/screens/topic_learning_screen.dart';
import '../features/profile/screens/profile_screen.dart';
import '../features/progress/screens/progress_screen.dart';
import '../features/quizzes/screens/quiz_result_screen.dart';
import '../features/quizzes/screens/quiz_screen.dart';
import '../features/recommendations/screens/recommendations_screen.dart';
import '../features/shell/scaffold_with_nav_bar.dart';
import 'routes.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

/// Bridges Riverpod auth state to GoRouter's refreshListenable.
class _AuthRefreshNotifier extends ChangeNotifier {
  void refresh() => notifyListeners();
}

int _intParam(GoRouterState state, String name) =>
    int.tryParse(state.pathParameters[name] ?? '') ?? -1;

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = _AuthRefreshNotifier();
  ref.listen<AuthState>(authControllerProvider, (_, __) => refresh.refresh());
  ref.onDispose(refresh.dispose);

  final router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: Routes.splash,
    refreshListenable: refresh,
    debugLogDiagnostics: false,
    redirect: (context, state) {
      final auth = ref.read(authControllerProvider);
      final location = state.matchedLocation;
      final isPublic = Routes.public.contains(location);

      switch (auth.status) {
        case AuthStatus.unknown:
          return location == Routes.splash ? null : Routes.splash;
        case AuthStatus.unauthenticated:
          if (location == Routes.login || location == Routes.register) {
            return null;
          }
          return Routes.login;
        case AuthStatus.authenticated:
          return isPublic ? Routes.home : null;
      }
    },
    routes: [
      GoRoute(
        path: Routes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: Routes.login,
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: LoginScreen()),
      ),
      GoRoute(
        path: Routes.register,
        builder: (context, state) => const RegisterScreen(),
      ),

      // Full-screen quiz flow (no bottom navigation).
      GoRoute(
        path: '/quiz/:subjectId/:topicId',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => QuizScreen(
          subjectId: _intParam(state, 'subjectId'),
          topicId: _intParam(state, 'topicId'),
        ),
        routes: [
          GoRoute(
            path: 'result',
            parentNavigatorKey: _rootNavigatorKey,
            builder: (context, state) => QuizResultScreen(
              subjectId: _intParam(state, 'subjectId'),
              topicId: _intParam(state, 'topicId'),
              result: state.extra is QuizResultArgs
                  ? state.extra as QuizResultArgs
                  : null,
            ),
          ),
        ],
      ),

      // Full-screen games area (no bottom navigation). GamesScreen is a
      // placeholder; the games teammate owns what goes here.
      GoRoute(
        path: Routes.games,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const GamesScreen(),
      ),

      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            ScaffoldWithNavBar(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(
              path: Routes.home,
              builder: (context, state) => const DashboardScreen(),
              routes: [
                GoRoute(
                  path: 'recommendations',
                  builder: (context, state) => const RecommendationsScreen(),
                ),
              ],
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: Routes.explore,
              builder: (context, state) => const ExploreScreen(),
              routes: [
                GoRoute(
                  path: 'subjects/:subjectId',
                  builder: (context, state) => SubjectDetailScreen(
                    subjectId: _intParam(state, 'subjectId'),
                  ),
                  routes: [
                    GoRoute(
                      path: 'topics/:topicId',
                      builder: (context, state) => TopicLearningScreen(
                        subjectId: _intParam(state, 'subjectId'),
                        topicId: _intParam(state, 'topicId'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: Routes.assistant,
              builder: (context, state) => const AssistantScreen(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: Routes.progress,
              builder: (context, state) => const ProgressScreen(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: Routes.profile,
              builder: (context, state) => const ProfileScreen(),
            ),
          ]),
        ],
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text('Page not found: ${state.uri.path}',
              textAlign: TextAlign.center),
        ),
      ),
    ),
  );
  ref.onDispose(router.dispose);
  return router;
});
