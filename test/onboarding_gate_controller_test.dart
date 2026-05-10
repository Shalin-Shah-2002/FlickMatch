import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flickmatch/controllers/onboarding_gate_controller.dart';

void main() {
  test('onboarding gate resets for a fresh authenticated session', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(container.read(onboardingGateProvider).isComplete, isFalse);

    await container.read(onboardingGateProvider.notifier).complete();
    expect(container.read(onboardingGateProvider).isComplete, isTrue);

    container.read(onboardingGateProvider.notifier).reset();
    expect(container.read(onboardingGateProvider).isComplete, isFalse);
  });
}
