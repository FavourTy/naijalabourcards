import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:hakito/src/config/routing/app_routes.dart';
import 'package:hakito/src/feature/explain/explain.dart';
import 'package:hakito/src/feature/library/library.dart';
import 'package:hakito/src/feature/main_nav/main_nav.dart';
import 'package:hakito/src/feature/model/model.dart';
import 'package:hakito/src/feature/onboarding/onboarding.dart';
import 'package:hakito/src/feature/settings/settings.dart';
import 'package:hakito/src/feature/splash/splash.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  bool onboarded() => ref.read(settingsControllerProvider).onboarded;

  return GoRouter(
    initialLocation: AppRoutes.splash,
    redirect: (context, state) {
      final path = state.matchedLocation;
      final inOnboarding = AppRoutes.onboardingPaths.contains(path);

      if (!onboarded() && !inOnboarding) return AppRoutes.language;
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashView(),
      ),
      GoRoute(
        path: AppRoutes.language,
        builder: (context, state) => const LanguageView(),
      ),
      GoRoute(
        path: AppRoutes.promise,
        builder: (context, state) => const PromiseView(),
      ),
      GoRoute(
        path: AppRoutes.offline,
        builder: (context, state) => const OfflineView(),
      ),
      GoRoute(
        path: AppRoutes.card,
        builder: (context, state) {
          final id = state.uri.queryParameters['id'] ?? '';
          return CardView(cardId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.explaining,
        builder: (context, state) => const ExplainingView(),
      ),
      GoRoute(
        path: AppRoutes.explainResult,
        builder: (context, state) => const ExplainResultView(),
      ),
      GoRoute(
        path: AppRoutes.model,
        builder: (context, state) => const ModelDownloadView(),
      ),
      GoRoute(
        path: AppRoutes.settingsLanguage,
        builder: (context, state) => const LanguageView(fromSettings: true),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => MainNavView(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.library,
                builder: (context, state) => const LibraryView(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.explain,
                builder: (context, state) => const ExplainView(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.settings,
                builder: (context, state) => const SettingsView(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
