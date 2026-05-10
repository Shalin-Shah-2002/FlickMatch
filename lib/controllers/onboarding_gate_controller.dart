import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/logging/app_logger.dart';

class OnboardingGateState {
  const OnboardingGateState({
    required this.isLoading,
    required this.isComplete,
  });

  final bool isLoading;
  final bool isComplete;

  OnboardingGateState copyWith({bool? isLoading, bool? isComplete}) {
    return OnboardingGateState(
      isLoading: isLoading ?? this.isLoading,
      isComplete: isComplete ?? this.isComplete,
    );
  }
}

class OnboardingGateController extends StateNotifier<OnboardingGateState> {
  OnboardingGateController()
    : super(const OnboardingGateState(isLoading: false, isComplete: false));

  Future<void> complete() async {
    await AppLogger.runAsync<void>(
      function: 'OnboardingGateController.complete',
      layer: 'onboarding_gate',
      action: () async {
        state = state.copyWith(isComplete: true);
      },
      responseMapper: (_) => {'isComplete': state.isComplete},
    );
  }

  void reset() {
    AppLogger.runSync<void>(
      function: 'OnboardingGateController.reset',
      layer: 'onboarding_gate',
      action: () => state = state.copyWith(isComplete: false),
      responseMapper: (_) => {'isComplete': state.isComplete},
    );
  }
}

final onboardingGateProvider =
    StateNotifierProvider<OnboardingGateController, OnboardingGateState>(
      (ref) => OnboardingGateController(),
    );
