import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../controllers/onboarding_controller.dart';
import '../../controllers/recommendations_controller.dart';
import '../../models/preference_card_model.dart';
import '../widgets/flickmatch_bottom_bar.dart';

class SwipeScreen extends ConsumerStatefulWidget {
  const SwipeScreen({super.key});

  @override
  ConsumerState<SwipeScreen> createState() => _SwipeScreenState();
}

class _SwipeScreenState extends ConsumerState<SwipeScreen> {
  final FocusNode _focusNode = FocusNode();
  Offset _dragOffset = Offset.zero;
  bool _isApplyingSwipe = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _focusNode.requestFocus();
      }
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _applySwipe(bool like) async {
    if (_isApplyingSwipe) return;
    _isApplyingSwipe = true;

    HapticFeedback.selectionClick();
    if (mounted) {
      setState(() => _dragOffset = Offset.zero);
    }

    final controller = ref.read(onboardingProvider.notifier);
    if (like) {
      controller.likeCurrentCard();
    } else {
      controller.skipCurrentCard();
    }

    final newState = ref.read(onboardingProvider);
    final recStatus = ref.read(recommendationsProvider).status;
    if (newState.isComplete && recStatus == RecommendationStatus.idle) {
      await ref
          .read(recommendationsProvider.notifier)
          .generate(newState.likedCards, skippedCards: newState.skippedCards);
    }

    _isApplyingSwipe = false;
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(onboardingProvider);
    final current = state.currentCard;
    final nextLeftCard = state.currentIndex + 1 < state.cards.length
        ? state.cards[state.currentIndex + 1]
        : null;
    final nextRightCard = state.currentIndex + 2 < state.cards.length
        ? state.cards[state.currentIndex + 2]
        : null;

    if (current == null) {
      return const SizedBox.shrink();
    }

    final progress = (state.currentIndex + 1) / state.cards.length;

    return KeyboardListener(
      focusNode: _focusNode,
      onKeyEvent: (event) {
        if (event is! KeyDownEvent) return;
        if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
          _applySwipe(true);
        }
        if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
          _applySwipe(false);
        }
      },
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFF0D2DF), Color(0xFFFDFCF9), Color(0xFFEDE8DE)],
            stops: [0, 0.5, 1],
          ),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compactHeight = constraints.maxHeight < 720;
            final compactWidth = constraints.maxWidth < 390;
            final horizontalPadding = compactWidth ? 16.0 : 24.0;

            return Column(
              children: [
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      horizontalPadding,
                      compactHeight ? 16 : 24,
                      horizontalPadding,
                      0,
                    ),
                    child: Column(
                      children: [
                        _TasteHeader(
                          current: state.currentIndex + 1,
                          total: state.cards.length,
                          progress: progress,
                        ),
                        SizedBox(height: compactHeight ? 16 : 22),
                        Expanded(
                          child: LayoutBuilder(
                            builder: (context, cardConstraints) {
                              final primaryWidthFactor =
                                  cardConstraints.maxWidth < 380 ? 0.84 : 0.80;
                              final primaryHeightFactor =
                                  cardConstraints.maxHeight < 560 ? 0.96 : 0.90;
                              final peekWidthFactor = primaryWidthFactor * 0.97;
                              final peekHeightFactor =
                                  primaryHeightFactor * 0.98;
                              final peekShift = cardConstraints.maxWidth < 380
                                  ? 96.0
                                  : 108.0;

                              Widget peekCard(
                                PreferenceCardModel card,
                                Offset offset,
                              ) {
                                return IgnorePointer(
                                  child: Transform.translate(
                                    offset: offset,
                                    child: Opacity(
                                      opacity: 0.56,
                                      child: FractionallySizedBox(
                                        widthFactor: peekWidthFactor,
                                        heightFactor: peekHeightFactor,
                                        child: _TasteProfileCard(card: card),
                                      ),
                                    ),
                                  ),
                                );
                              }

                              return Stack(
                                alignment: Alignment.center,
                                children: [
                                  if (nextLeftCard != null)
                                    peekCard(
                                      nextLeftCard,
                                      Offset(-peekShift, 14),
                                    ),
                                  if (nextRightCard != null)
                                    peekCard(
                                      nextRightCard,
                                      Offset(peekShift, 14),
                                    ),
                                  GestureDetector(
                                    onPanUpdate: (details) {
                                      setState(
                                        () => _dragOffset += details.delta,
                                      );
                                    },
                                    onPanEnd: (_) {
                                      if (_dragOffset.dx.abs() > 96) {
                                        _applySwipe(_dragOffset.dx > 0);
                                      } else {
                                        setState(
                                          () => _dragOffset = Offset.zero,
                                        );
                                      }
                                    },
                                    child: AnimatedSwitcher(
                                      duration: const Duration(
                                        milliseconds: 260,
                                      ),
                                      switchInCurve: Curves.easeOutCubic,
                                      switchOutCurve: Curves.easeInCubic,
                                      child: Transform.translate(
                                        key: ValueKey(current.id),
                                        offset: _dragOffset,
                                        child: Transform.rotate(
                                          angle:
                                              (_dragOffset.dx / 26).clamp(
                                                -7,
                                                7,
                                              ) *
                                              math.pi /
                                              180,
                                          child: FractionallySizedBox(
                                            widthFactor: primaryWidthFactor,
                                            heightFactor: primaryHeightFactor,
                                            child: _TasteProfileCard(
                                              card: current,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                        SizedBox(height: compactHeight ? 12 : 16),
                        _SwipeActions(
                          onSkip: () => _applySwipe(false),
                          onLike: () => _applySwipe(true),
                        ),
                        SizedBox(height: compactHeight ? 14 : 20),
                      ],
                    ),
                  ),
                ),
                const FlickmatchBottomBar(),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _TasteHeader extends StatelessWidget {
  const _TasteHeader({
    required this.current,
    required this.total,
    required this.progress,
  });

  final int current;
  final int total;
  final double progress;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 350;

        return Row(
          children: [
            Expanded(
              flex: 5,
              child: FittedBox(
                alignment: Alignment.centerLeft,
                fit: BoxFit.scaleDown,
                child: Text(
                  'Taste Profile',
                  maxLines: 1,
                  style: TextStyle(
                    color: const Color(0xFF4A4546),
                    fontSize: compact ? 19 : 21,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0,
                  ),
                ),
              ),
            ),
            SizedBox(width: compact ? 10 : 14),
            Text(
              '$current / $total',
              style: TextStyle(
                color: Colors.black,
                fontSize: compact ? 19 : 21,
                fontWeight: FontWeight.w800,
                letterSpacing: 0,
              ),
            ),
            SizedBox(width: compact ? 10 : 14),
            Expanded(
              flex: 4,
              child: SizedBox(
                height: compact ? 11 : 13,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: progress,
                    backgroundColor: const Color(0xFFE3E3E3),
                    color: Colors.black,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _TasteProfileCard extends StatelessWidget {
  const _TasteProfileCard({required this.card});

  final PreferenceCardModel card;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = math.min(constraints.maxWidth, 690.0);
        final height = math.min(constraints.maxHeight, 580.0);
        final compact = width < 390 || height < 500;
        final radius = compact ? 38.0 : 54.0;

        return SizedBox(
          width: width,
          height: height,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(radius),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.07),
                  blurRadius: 42,
                  offset: const Offset(0, 24),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(radius),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _SoftShapePainter(card.category),
                    ),
                  ),
                  Positioned(
                    left: 24,
                    right: 24,
                    top: 20,
                    height: height * (compact ? 0.42 : 0.48),
                    child: _TasteVisualStage(card: card),
                  ),
                  Positioned(
                    left: compact ? 30 : 52,
                    right: compact ? 26 : 52,
                    bottom: compact ? 28 : 44,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          card.category.toUpperCase(),
                          style: const TextStyle(
                            color: Color(0xFF575253),
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          card.label,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: compact ? 31 : 38,
                            height: 1.02,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          card.description,
                          maxLines: compact ? 2 : 3,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: const Color(0xFF5A5556),
                            fontSize: compact ? 17 : 21,
                            height: 1.24,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 0,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _TasteVisualStage extends StatelessWidget {
  const _TasteVisualStage({required this.card});

  final PreferenceCardModel card;

  @override
  Widget build(BuildContext context) {
    final colors = _paletteFor(card.id);

    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = (constraints.maxWidth / 310).clamp(0.68, 0.9);

        return Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              left: 0,
              bottom: 10,
              child: Transform.rotate(
                angle: -0.05,
                child: _PosterPhone(
                  color: colors[0],
                  label: 'Discover',
                  icon: card.icon,
                  scale: scale * 0.98,
                ),
              ),
            ),
            Positioned(
              top: 2,
              child: Transform.rotate(
                angle: 0.02,
                child: _PosterPhone(
                  color: colors[1],
                  label: 'Activities',
                  icon: card.icon,
                  scale: scale * 1.04,
                ),
              ),
            ),
            Positioned(
              right: 0,
              bottom: 0,
              child: Transform.rotate(
                angle: 0.04,
                child: _PosterPhone(
                  color: colors[2],
                  label: 'Details',
                  icon: card.icon,
                  scale: scale * 0.95,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _PosterPhone extends StatelessWidget {
  const _PosterPhone({
    required this.color,
    required this.label,
    required this.icon,
    required this.scale,
  });

  final Color color;
  final String label;
  final IconData icon;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final width = 112.0 * scale;
    final height = 202.0 * scale;

    return Opacity(
      opacity: 0.78,
      child: Container(
        width: width,
        height: height,
        padding: EdgeInsets.all(10 * scale),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(30 * scale),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.84),
            width: 3,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.11),
              blurRadius: 20,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 54 * scale,
                height: 12 * scale,
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.82),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            SizedBox(height: 18 * scale),
            Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.black.withValues(alpha: 0.62),
                fontSize: 15 * scale,
                height: 1.0,
                fontWeight: FontWeight.w900,
              ),
            ),
            const Spacer(),
            Align(
              alignment: Alignment.center,
              child: Container(
                width: 74 * scale,
                height: 74 * scale,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.45),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 30 * scale, color: Colors.black54),
              ),
            ),
            const Spacer(),
            Container(
              height: 28 * scale,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.44),
                borderRadius: BorderRadius.circular(99),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SwipeActions extends StatelessWidget {
  const _SwipeActions({required this.onSkip, required this.onLike});

  final VoidCallback onSkip;
  final VoidCallback onLike;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 350;

        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _RoundActionButton(
              size: compact ? 76 : 84,
              background: Colors.white,
              foreground: Colors.black,
              border: Border.all(color: Colors.black, width: 2),
              icon: Icons.close,
              iconSize: compact ? 38 : 42,
              onPressed: onSkip,
            ),
            SizedBox(width: compact ? 24 : 30),
            _RoundActionButton(
              size: compact ? 96 : 106,
              background: Colors.black,
              foreground: Colors.white,
              icon: Icons.favorite,
              iconSize: compact ? 50 : 56,
              onPressed: onLike,
              shadow: true,
            ),
          ],
        );
      },
    );
  }
}

class _RoundActionButton extends StatelessWidget {
  const _RoundActionButton({
    required this.size,
    required this.background,
    required this.foreground,
    required this.icon,
    required this.iconSize,
    required this.onPressed,
    this.border,
    this.shadow = false,
  });

  final double size;
  final Color background;
  final Color foreground;
  final IconData icon;
  final double iconSize;
  final VoidCallback onPressed;
  final Border? border;
  final bool shadow;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: Ink(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: background,
            shape: BoxShape.circle,
            border: border,
            boxShadow: shadow
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.12),
                      blurRadius: 22,
                      offset: const Offset(18, 14),
                    ),
                  ]
                : null,
          ),
          child: Icon(icon, color: foreground, size: iconSize),
        ),
      ),
    );
  }
}

class _SoftShapePainter extends CustomPainter {
  const _SoftShapePainter(this.seed);

  final String seed;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.fill
      ..color = _shapeColor(seed);

    final path = Path()
      ..moveTo(size.width * 0.13, size.height * 0.18)
      ..lineTo(size.width * 0.82, size.height * 0.18)
      ..lineTo(size.width * 1.08, size.height * 0.44)
      ..lineTo(size.width * 0.76, size.height * 1.06)
      ..lineTo(size.width * 0.27, size.height * 1.06)
      ..lineTo(size.width * -0.08, size.height * 0.66)
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _SoftShapePainter oldDelegate) {
    return oldDelegate.seed != seed;
  }
}

Color _shapeColor(String seed) {
  return switch (seed) {
    'Mood' => const Color(0xFFF3EEE0),
    'Pace' => const Color(0xFFEFF2E5),
    'Visual Vibe' => const Color(0xFFF1EAE0),
    'Known Title' => const Color(0xFFEAF0F0),
    _ => const Color(0xFFF5EFDF),
  };
}

List<Color> _paletteFor(String id) {
  final palettes = <List<Color>>[
    [Color(0xFFFFE78E), Color(0xFFDDE7F8), Color(0xFFF4B7D8)],
    [Color(0xFFE8F2D2), Color(0xFFFFEAA6), Color(0xFFE7C9EF)],
    [Color(0xFFF7D5DF), Color(0xFFDBF0E8), Color(0xFFF5E3A4)],
    [Color(0xFFDCE9FF), Color(0xFFF8D1B2), Color(0xFFE4F4D7)],
  ];

  final index =
      id.codeUnits.fold<int>(0, (sum, unit) => sum + unit) % palettes.length;
  return palettes[index];
}
