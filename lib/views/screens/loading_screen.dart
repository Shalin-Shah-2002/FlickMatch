import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../controllers/app_flow_controller.dart';
import '../../controllers/onboarding_controller.dart';
import '../../controllers/recommendations_controller.dart';
import '../widgets/flickmatch_bottom_bar.dart';

class LoadingScreen extends ConsumerStatefulWidget {
  const LoadingScreen({super.key});

  @override
  ConsumerState<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends ConsumerState<LoadingScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(recommendationsProvider);

    if (state.status == RecommendationStatus.error) {
      return _LoadingError(
        message: state.errorMessage ?? 'Something went wrong.',
        onBack: () => ref.read(appFlowProvider.notifier).showSwipe(),
        onRetry: () {
          final taste = ref.read(onboardingProvider);
          ref
              .read(recommendationsProvider.notifier)
              .generate(taste.likedCards, skippedCards: taste.skippedCards);
        },
      );
    }

    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFE4EE), Color(0xFFFFFBF8), Color(0xFFF3EEE7)],
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: Opacity(
              opacity: 0.16,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(28, 36, 28, 26),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(54),
                    border: Border.all(color: Colors.black12, width: 5),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.09),
                        blurRadius: 36,
                        offset: const Offset(0, 18),
                      ),
                    ],
                  ),
                  child: const _GhostPhoneContent(),
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.78),
              ),
            ),
          ),
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 34),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedBuilder(
                    animation: _pulseController,
                    builder: (context, child) {
                      final pulse = 0.9 + (_pulseController.value * 0.14);
                      return Transform.scale(
                        scale: pulse,
                        child: Container(
                          width: 136,
                          height: 136,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: const Color(0xFFFFCFE1),
                              width: 12,
                            ),
                            color: Colors.white.withValues(alpha: 0.55),
                          ),
                          child: Center(
                            child: Container(
                              width: 74,
                              height: 74,
                              decoration: const BoxDecoration(
                                color: Color(0xFFFFCDE2),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.favorite,
                                color: Color(0xFF351321),
                                size: 38,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 76),
                  const Text(
                    'Finding your\nmatches...',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 48,
                      height: 1.08,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0,
                      fontFamily: 'Avenir',
                    ),
                  ),
                  const SizedBox(height: 28),
                  const Text(
                    'Curating the perfect cinematic binge...',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color(0xFF544A4E),
                      fontSize: 21,
                      height: 1.25,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0,
                      fontFamily: 'Avenir',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GhostPhoneContent extends StatelessWidget {
  const _GhostPhoneContent();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          top: 34,
          left: 0,
          right: 0,
          child: Center(
            child: Container(
              width: 96,
              height: 28,
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(99),
              ),
            ),
          ),
        ),
        const Positioned(
          top: 132,
          left: 40,
          child: Icon(Icons.arrow_back_ios_new, size: 28),
        ),
        Positioned(
          top: 274,
          left: 70,
          right: 70,
          child: Transform.rotate(
            angle: -0.16,
            child: Container(
              height: 112,
              decoration: BoxDecoration(
                color: const Color(0xFFFFE58D),
                borderRadius: BorderRadius.circular(32),
              ),
            ),
          ),
        ),
        Positioned(
          left: 42,
          right: 42,
          bottom: 72,
          child: const FlickmatchBottomBar(),
        ),
      ],
    );
  }
}

class _LoadingError extends StatelessWidget {
  const _LoadingError({
    required this.message,
    required this.onBack,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onBack;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(color: Color(0xFFFFD6E7)),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(34),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 52),
                const SizedBox(height: 14),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 18, height: 1.3),
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    OutlinedButton(
                      onPressed: onBack,
                      child: const Text('Back'),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: onRetry,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
