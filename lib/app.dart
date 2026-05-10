import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'controllers/app_flow_controller.dart';
import 'controllers/auth_controller.dart';
import 'controllers/onboarding_gate_controller.dart';
import 'controllers/recommendations_controller.dart';
import 'core/theme/app_theme.dart';
import 'views/screens/auth_screen.dart';
import 'views/screens/loading_screen.dart';
import 'views/screens/onboarding_screen.dart';
import 'views/screens/profile_screen.dart';
import 'views/screens/results_screen.dart';
import 'views/screens/swipe_screen.dart';
import 'views/screens/watchlist_screen.dart';

class FlickMatchApp extends ConsumerWidget {
  const FlickMatchApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen<RecommendationsState>(recommendationsProvider, (prev, next) {
      if (prev?.status == next.status) {
        return;
      }
      if (next.status == RecommendationStatus.loading) {
        ref.read(appFlowProvider.notifier).showLoading();
      }
      if (next.status == RecommendationStatus.success) {
        Future<void>.delayed(const Duration(milliseconds: 1200), () {
          if (!context.mounted) {
            return;
          }
          final latest = ref.read(recommendationsProvider).status;
          if (latest == RecommendationStatus.success) {
            ref.read(appFlowProvider.notifier).showResults();
          }
        });
      }
    });

    final stage = ref.watch(appFlowProvider);
    final onboardingGate = ref.watch(onboardingGateProvider);
    final authUserAsync = ref.watch(firebaseAuthStateProvider);

    ref.listen<AsyncValue<User?>>(firebaseAuthStateProvider, (_, next) {
      next.whenData((user) {
        if (user != null) {
          ref.read(onboardingGateProvider.notifier).reset();
        }
      });
    });

    return MaterialApp(
      title: 'FlickMatch',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: Scaffold(
        body: SafeArea(
          bottom: false,
          child: onboardingGate.isLoading
              ? const Center(child: CircularProgressIndicator())
              : onboardingGate.isComplete
              ? authUserAsync.when(
                  data: (user) {
                    if (user == null) {
                      return const AuthScreen(key: ValueKey('auth'));
                    }

                    return AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: switch (stage) {
                        AppStage.swipe => const SwipeScreen(
                          key: ValueKey('swipe'),
                        ),
                        AppStage.loading => const LoadingScreen(
                          key: ValueKey('loading'),
                        ),
                        AppStage.results => const ResultsScreen(
                          key: ValueKey('results'),
                        ),
                        AppStage.watchlist => const WatchlistScreen(
                          key: ValueKey('watchlist'),
                        ),
                        AppStage.profile => const ProfileScreen(
                          key: ValueKey('profile'),
                        ),
                      },
                    );
                  },
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (_, _) => const AuthScreen(
                    key: ValueKey('auth_fallback_on_stream_error'),
                  ),
                )
              : const OnboardingScreen(key: ValueKey('onboarding')),
        ),
      ),
    );
  }
}
