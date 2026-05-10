import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../controllers/onboarding_gate_controller.dart';
import '../../core/theme/onboarding_tokens.dart';
import '../../models/models.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _pageIndex = 0;

  static const List<OnboardingSlideModel> _slides = [
    OnboardingSlideModel(
      title: 'Discover,\nCreate,\nEnjoy',
      description:
          'Dive into a world of curated cinema and anime. Find your next '
          'favorite story without the endless scrolling.',
      background: [OnboardingColors.pageOneTop, OnboardingColors.pageOneBottom],
      artworkType: OnboardingArtworkType.hero,
    ),
    OnboardingSlideModel(
      title: 'Swipe to Match',
      description:
          'Discover your next favorite film. Swipe right to build your taste '
          'profile, or left to pass. We\'ll handle the rest.',
      background: [OnboardingColors.pageNeutral, OnboardingColors.pageNeutral],
      artworkType: OnboardingArtworkType.swipeCard,
    ),
    OnboardingSlideModel(
      title: 'Your Watchlist,\nSimplified',
      description:
          'Build a custom list of films and shows you love. We\'ll curate '
          'the chaos into a serene collection just for you.',
      background: [
        OnboardingColors.pageThreeTop,
        OnboardingColors.pageThreeBottom,
      ],
      artworkType: OnboardingArtworkType.watchlistCard,
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final compactScale = (screenWidth / 390).clamp(0.9, 1.0);

    return PageView.builder(
      controller: _pageController,
      itemCount: _slides.length,
      onPageChanged: (index) => setState(() => _pageIndex = index),
      itemBuilder: (context, index) {
        final slide = _slides[index];
        final isFirstPage = index == 0;
        final isLastPage = index == _slides.length - 1;
        final titleStyle =
            (isFirstPage
                    ? OnboardingTypography.heroHeading
                    : OnboardingTypography.heading)
                .copyWith(fontSize: (isFirstPage ? 29.0 : 32.0) * compactScale);
        final descriptionStyle =
            (isFirstPage
                    ? OnboardingTypography.heroBody
                    : OnboardingTypography.body)
                .copyWith(fontSize: (isFirstPage ? 19.0 : 21.0) * compactScale);

        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: slide.background,
            ),
          ),
          child: Stack(
            children: [
              if (isFirstPage) const _HeroBackdrop(),
              SafeArea(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: OnboardingSizing.pageMaxWidth,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: OnboardingSpacing.pageHorizontal,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(height: isFirstPage ? 18 : 28),

                          if (isFirstPage)
                            const Center(
                              child: Text(
                                'FlickMatch',
                                style: OnboardingTypography.brand,
                              ),
                            )
                          else
                            _TopNav(
                              pageIndex: _pageIndex,
                              onBack: () => _goToPage(_pageIndex - 1),
                              onSkip: _completeOnboarding,
                              totalPages: _slides.length,
                            ),

                          SizedBox(height: isFirstPage ? 18 : 20),

                          Expanded(
                            child: Align(
                              alignment: Alignment.topCenter,
                              child: _Artwork(artworkType: slide.artworkType),
                            ),
                          ),

                          SizedBox(height: isFirstPage ? 8 : 20),

                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: isFirstPage ? 10 : 0,
                            ),
                            child: Text(
                              slide.title,
                              textAlign: TextAlign.center,
                              style: titleStyle,
                            ),
                          ),

                          SizedBox(
                            height: isFirstPage
                                ? 16
                                : OnboardingSpacing.titleBottom,
                          ),

                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: isFirstPage ? 10 : 0,
                            ),
                            child: Text(
                              slide.description,
                              textAlign: TextAlign.center,
                              style: descriptionStyle,
                            ),
                          ),

                          const SizedBox(height: 16),

                          if (isFirstPage)
                            Center(
                              child: _PageIndicator(
                                activeIndex: _pageIndex,
                                totalPages: _slides.length,
                              ),
                            ),

                          const SizedBox(height: 16),

                          _NextButton(
                            label: isLastPage ? 'Get Started' : 'Next',
                            onPressed: () {
                              if (isLastPage) {
                                _completeOnboarding();
                              } else {
                                _goToPage(_pageIndex + 1);
                              }
                            },
                          ),

                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _completeOnboarding() async {
    await ref.read(onboardingGateProvider.notifier).complete();
  }

  Future<void> _goToPage(int page) async {
    await _pageController.animateToPage(
      page,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Top navigation (pages 2 & 3)
// ─────────────────────────────────────────────────────────────────────────────

class _TopNav extends StatelessWidget {
  const _TopNav({
    required this.pageIndex,
    required this.onBack,
    required this.onSkip,
    required this.totalPages,
  });

  final int pageIndex;
  final VoidCallback onBack;
  final VoidCallback onSkip;
  final int totalPages;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Back arrow
        GestureDetector(
          onTap: onBack,
          child: Container(
            width: OnboardingSizing.navIconHit,
            height: OnboardingSizing.navIconHit,
            alignment: Alignment.center,
            child: const Icon(
              Icons.arrow_back_ios_new_rounded,
              size: OnboardingSizing.navIconSize,
              color: OnboardingColors.primaryText,
            ),
          ),
        ),
        const Spacer(),
        // Centre pill indicator
        _PageIndicator(activeIndex: pageIndex, totalPages: totalPages),
        const Spacer(),
        // Skip
        TextButton(
          onPressed: onSkip,
          style: TextButton.styleFrom(
            foregroundColor: OnboardingColors.mutedText,
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: const Text('Skip', style: OnboardingTypography.navLabel),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Pill page indicator
// ─────────────────────────────────────────────────────────────────────────────

class _PageIndicator extends StatelessWidget {
  const _PageIndicator({required this.activeIndex, required this.totalPages});

  final int activeIndex;
  final int totalPages;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(totalPages, (index) {
        final isActive = index == activeIndex;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          width: isActive
              ? OnboardingSizing.activeIndicatorWidth
              : OnboardingSizing.indicatorWidth,
          height: OnboardingSizing.indicatorHeight,
          margin: const EdgeInsets.symmetric(
            horizontal: OnboardingSpacing.indicatorGap / 2,
          ),
          decoration: BoxDecoration(
            color: isActive ? OnboardingColors.black : OnboardingColors.subtle,
            borderRadius: BorderRadius.circular(999),
          ),
        );
      }),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Next / Get Started button
// ─────────────────────────────────────────────────────────────────────────────

class _NextButton extends StatelessWidget {
  const _NextButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: OnboardingSizing.nextButtonHeight,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: OnboardingColors.black,
          foregroundColor: OnboardingColors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(OnboardingRadius.button),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(label, style: OnboardingTypography.button),
            if (label != 'Get Started') ...[
              const SizedBox(width: 8),
              const Text(
                '→',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: OnboardingColors.white,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Artwork dispatcher
// ─────────────────────────────────────────────────────────────────────────────

class _Artwork extends StatelessWidget {
  const _Artwork({required this.artworkType});

  final OnboardingArtworkType artworkType;

  @override
  Widget build(BuildContext context) {
    return switch (artworkType) {
      OnboardingArtworkType.hero => const _HeroArtwork(),
      OnboardingArtworkType.swipeCard => const _SwipeArtwork(
        showWatchlistPill: false,
      ),
      OnboardingArtworkType.watchlistCard => const _WatchlistArtwork(),
    };
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Slide 1 – Hero artwork  (phone frame + floating icon bubbles)
// ─────────────────────────────────────────────────────────────────────────────

class _HeroArtwork extends StatelessWidget {
  const _HeroArtwork();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final phoneWidth = math.min(constraints.maxWidth * 0.9, 312.0);
        final phoneHeight = math.min(constraints.maxHeight * 0.96, 430.0);
        final leftInset = (constraints.maxWidth - phoneWidth) / 2;
        final badgeSize = math.min(
          OnboardingSizing.heroBadgeSize,
          phoneWidth * 0.3,
        );
        const phoneTop = 8.0;

        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: leftInset,
              top: phoneTop,
              width: phoneWidth,
              height: phoneHeight,
              child: const _HeroPhoneMockup(),
            ),
            Positioned(
              top: phoneTop + 2,
              right: leftInset - (badgeSize * 0.16),
              child: _CinemaBadge(
                color: OnboardingColors.white,
                icon: Icons.movie_creation_rounded,
                size: badgeSize,
              ),
            ),
            Positioned(
              top: phoneTop + (phoneHeight * 0.58),
              right: leftInset - (badgeSize * 0.34),
              child: _CinemaBadge(
                color: const Color(0xFFF1C0D9),
                icon: Icons.theater_comedy_rounded,
                size: badgeSize * 0.82,
              ),
            ),
            Positioned(
              top: phoneTop + phoneHeight - (badgeSize * 0.72),
              left: leftInset - (badgeSize * 0.18),
              child: _CinemaBadge(
                color: OnboardingColors.accentLavender,
                icon: Icons.local_movies_rounded,
                size: badgeSize,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _HeroBackdrop extends StatelessWidget {
  const _HeroBackdrop();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        children: const [
          Positioned(
            top: -36,
            left: -70,
            child: _BackdropOrb(size: 210, color: OnboardingColors.orbCream),
          ),
          Positioned(
            top: 260,
            right: -54,
            child: _BackdropOrb(size: 180, color: OnboardingColors.orbPeach),
          ),
          Positioned(
            bottom: 120,
            left: -26,
            child: _BackdropOrb(size: 150, color: OnboardingColors.orbCream),
          ),
        ],
      ),
    );
  }
}

class _BackdropOrb extends StatelessWidget {
  const _BackdropOrb({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        boxShadow: [BoxShadow(color: color, blurRadius: 72, spreadRadius: 18)],
      ),
    );
  }
}

class _HeroPhoneMockup extends StatelessWidget {
  const _HeroPhoneMockup();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: OnboardingColors.phoneFrame,
        borderRadius: BorderRadius.circular(42),
        boxShadow: const [
          BoxShadow(
            color: OnboardingColors.heroShadow,
            blurRadius: 34,
            offset: Offset(0, 22),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(42),
        child: Stack(
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      OnboardingColors.phoneSurface,
                      const Color(0xFFFDF6EA),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              left: 10,
              top: 38,
              bottom: 34,
              child: Container(
                width: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFF1F2125),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            Positioned(
              right: 10,
              top: 38,
              bottom: 34,
              child: Container(
                width: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFF1F2125),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(26, 22, 26, 20),
              child: Column(
                children: const [
                  Expanded(
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: _HealthScoreDashboard(),
                    ),
                  ),
                  SizedBox(height: 14),
                  _HeroActionRow(),
                  SizedBox(height: 18),
                  _AssistantMessageCard(),
                  SizedBox(height: 8),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HealthScoreDashboard extends StatelessWidget {
  const _HealthScoreDashboard();

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.topCenter,
      child: SizedBox(
        width: 212,
        height: 212,
        child: Stack(
          alignment: Alignment.center,
          children: const [
            CustomPaint(size: Size.square(212), painter: _ScoreRingPainter()),
            _MetricChip(
              alignment: Alignment(-0.56, -0.58),
              color: OnboardingColors.accentBlue,
              icon: Icons.psychology_alt_outlined,
            ),
            _MetricChip(
              alignment: Alignment(-0.2, -0.8),
              color: OnboardingColors.accentPink,
              icon: Icons.favorite_border_rounded,
            ),
            _MetricChip(
              alignment: Alignment(0.28, -0.86),
              color: OnboardingColors.accentYellow,
              icon: Icons.workspace_premium_outlined,
            ),
            _MetricChip(
              alignment: Alignment(0.86, -0.08),
              color: OnboardingColors.accentGreen,
              icon: Icons.auto_awesome_outlined,
            ),
            _MetricChip(
              alignment: Alignment(-0.82, 0.22),
              color: OnboardingColors.accentGreen,
              icon: Icons.theaters_outlined,
            ),
            _MetricChip(
              alignment: Alignment(0.5, 0.68),
              color: OnboardingColors.accentBlue,
              icon: Icons.animation_outlined,
            ),
            Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '8.8',
                      style: TextStyle(
                        fontSize: 72,
                        height: 0.95,
                        fontWeight: FontWeight.w500,
                        fontFamily: 'sans-serif',
                        color: OnboardingColors.primaryText,
                      ),
                    ),
                    SizedBox(height: 6),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'your health score',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w500,
                            fontFamily: 'sans-serif',
                            color: OnboardingColors.secondaryText,
                          ),
                        ),
                        SizedBox(width: 6),
                        Icon(
                          Icons.info_outline,
                          size: 14,
                          color: OnboardingColors.secondaryText,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScoreRingPainter extends CustomPainter {
  const _ScoreRingPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final rect = Rect.fromCircle(center: center, radius: size.width * 0.34);
    final basePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 24
      ..strokeCap = StrokeCap.round;

    void drawSegment(double startAngle, double sweepAngle, Color color) {
      canvas.drawArc(
        rect,
        startAngle,
        sweepAngle,
        false,
        basePaint..color = color,
      );
    }

    drawSegment(-2.9, 0.72, OnboardingColors.accentYellow);
    drawSegment(-1.36, 0.84, OnboardingColors.accentYellow);
    drawSegment(-0.42, 0.56, OnboardingColors.accentGreen);
    drawSegment(0.66, 0.94, OnboardingColors.accentPink);
    drawSegment(1.9, 0.92, OnboardingColors.accentBlue);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _MetricChip extends StatelessWidget {
  const _MetricChip({
    required this.alignment,
    required this.color,
    required this.icon,
  });

  final Alignment alignment;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          boxShadow: const [
            BoxShadow(
              color: Color(0x12000000),
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Icon(icon, size: 17, color: OnboardingColors.primaryText),
      ),
    );
  }
}

class _HeroActionRow extends StatelessWidget {
  const _HeroActionRow();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Flexible(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: OnboardingColors.black,
              borderRadius: BorderRadius.circular(999),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x1F000000),
                  blurRadius: 10,
                  offset: Offset(0, 5),
                ),
              ],
            ),
            child: const FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                'Check-up',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'sans-serif',
                  color: OnboardingColors.white,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        const _MiniRoundIcon(icon: Icons.favorite_outline_rounded),
        const SizedBox(width: 8),
        const _MiniRoundIcon(icon: Icons.theaters_outlined),
        const SizedBox(width: 8),
        const _MiniRoundIcon(icon: Icons.send_outlined),
      ],
    );
  }
}

class _MiniRoundIcon extends StatelessWidget {
  const _MiniRoundIcon({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.8),
        shape: BoxShape.circle,
        border: Border.all(color: OnboardingColors.iconStroke),
      ),
      child: Icon(icon, size: 18, color: OnboardingColors.primaryText),
    );
  }
}

class _AssistantMessageCard extends StatelessWidget {
  const _AssistantMessageCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: OnboardingColors.assistantCard,
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(
            color: Color(0x16000000),
            blurRadius: 18,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Daily assistant',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'sans-serif',
                    color: OnboardingColors.secondaryText,
                  ),
                ),
                const SizedBox(height: 6),
                Text.rich(
                  TextSpan(
                    style: const TextStyle(
                      fontSize: 13,
                      height: 1.25,
                      fontWeight: FontWeight.w500,
                      fontFamily: 'sans-serif',
                      color: OnboardingColors.primaryText,
                    ),
                    children: const [
                      TextSpan(text: 'Taigo, your score dropped '),
                      TextSpan(
                        text: '28%',
                        style: TextStyle(
                          color: OnboardingColors.assistantAccent,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      TextSpan(text: ' last week.'),
                    ],
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: OnboardingColors.black,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: const Text(
                    'Discuss',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'sans-serif',
                      color: OnboardingColors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Align(
            alignment: Alignment.bottomCenter,
            child: Opacity(
              opacity: 0.2,
              child: Icon(
                Icons.favorite_rounded,
                size: 44,
                color: OnboardingColors.assistantAccent,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CinemaBadge extends StatelessWidget {
  const _CinemaBadge({
    required this.color,
    required this.icon,
    required this.size,
  });

  final Color color;
  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: OnboardingColors.iconStroke),
        boxShadow: const [
          BoxShadow(
            color: Color(0x18000000),
            blurRadius: 18,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Icon(icon, size: size * 0.34, color: OnboardingColors.black),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Slide 2 – Swipe card artwork  (two tilted side cards + center card)
// ─────────────────────────────────────────────────────────────────────────────

class _SwipeArtwork extends StatelessWidget {
  const _SwipeArtwork({required this.showWatchlistPill});

  final bool showWatchlistPill;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Left tilted card
        Positioned(
          left: OnboardingSizing.sideLeftOffset,
          top: OnboardingSizing.sideLeftTop,
          child: Transform.rotate(
            angle: OnboardingSizing.sideLeftRotation,
            child: _SidePosterCard(
              width: OnboardingSizing.sideCardWidth,
              height: OnboardingSizing.sideCardHeight,
              color: OnboardingColors.accentYellow,
            ),
          ),
        ),

        // Right tilted card
        Positioned(
          right: OnboardingSizing.sideRightOffset,
          top: OnboardingSizing.sideRightTop,
          child: Transform.rotate(
            angle: OnboardingSizing.sideRightRotation,
            child: _SidePosterCard(
              width: OnboardingSizing.sideCardWidth,
              height: OnboardingSizing.sideCardHeight,
              color: OnboardingColors.white,
            ),
          ),
        ),

        // Centre main card
        Align(
          alignment: Alignment.topCenter,
          child: Container(
            width: OnboardingSizing.cardWidth,
            height: OnboardingSizing.cardHeight,
            decoration: BoxDecoration(
              color: OnboardingColors.cardBase,
              borderRadius: BorderRadius.circular(OnboardingRadius.card),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x28000000),
                  blurRadius: 28,
                  offset: Offset(0, 14),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Poster placeholder
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: OnboardingColors.phoneFrame,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(OnboardingRadius.card),
                      ),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.movie_rounded,
                        size: OnboardingSizing.cardPhoneIconSize,
                        color: Color(0xFF2E3139),
                      ),
                    ),
                  ),
                ),

                // Card info bottom
                Padding(
                  padding: const EdgeInsets.all(OnboardingSizing.cardPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'The Grand Budapest\nHotel',
                        style: OnboardingTypography.filmTitle,
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Comedy, Drama • 2014',
                        style: OnboardingTypography.filmMeta,
                      ),
                      if (showWatchlistPill) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: OnboardingColors.accentGreen,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.bookmark_added_rounded,
                                size: 16,
                                color: OnboardingColors.primaryText,
                              ),
                              SizedBox(width: 6),
                              Text(
                                'Saved to Watchlist',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: OnboardingColors.primaryText,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        // Rating badge – top-right of centre card
        Positioned(
          top: OnboardingSizing.ratingBadgeOffsetTop,
          right: OnboardingSizing.ratingBadgeOffsetRight,
          child: Container(
            width: OnboardingRadius.filmBadge * 2,
            height: OnboardingRadius.filmBadge * 2,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: OnboardingColors.white,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: OnboardingColors.accentPink,
                width: OnboardingSizing.ratingBorder,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x18000000),
                  blurRadius: 8,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: const Text('8.8', style: OnboardingTypography.rating),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Slide 3 – Watchlist artwork  (multi-device mockup with feature chips)
// ─────────────────────────────────────────────────────────────────────────────

class _WatchlistArtwork extends StatelessWidget {
  const _WatchlistArtwork();

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Large circular background disc
        Positioned.fill(
          child: Center(
            child: Container(
              width: 300,
              height: 300,
              decoration: const BoxDecoration(
                color: Color(0xFFEFE8E0),
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),

        // Primary phone (centre-left)
        Positioned(
          left: 10,
          top: 20,
          child: _PhoneMockup(
            width: 140,
            height: 260,
            color: const Color(0xFFF7F2EC),
            headerColor: const Color(0xFFD4C9B5),
            label: 'Activities\njust for your\ntaste.',
          ),
        ),

        // Secondary phone (centre-right, slightly behind)
        Positioned(
          right: 10,
          top: 60,
          child: _PhoneMockup(
            width: 130,
            height: 230,
            color: const Color(0xFFF0E9E0),
            headerColor: const Color(0xFFCBC0A8),
            label: 'Audience flow',
          ),
        ),

        // Floating star bubble (top-right)
        const Positioned(
          top: 18,
          right: 30,
          child: _SmallBubble(
            icon: Icons.star_rounded,
            color: OnboardingColors.white,
          ),
        ),

        // Floating heart bubble (mid-right)
        const Positioned(
          top: 130,
          right: -8,
          child: _SmallBubble(
            icon: Icons.favorite_rounded,
            color: OnboardingColors.accentPink,
          ),
        ),

        // Feature chip – "Get sorted"
        Positioned(
          left: 4,
          bottom: 40,
          child: _FeatureChip(
            label: 'Get\nSorted',
            color: OnboardingColors.accentGreen,
          ),
        ),

        // Feature chip – "Charity scaling"
        Positioned(
          right: 0,
          bottom: 20,
          child: _FeatureChip(
            label: 'Curate\nYour List',
            color: OnboardingColors.accentYellow,
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Reusable small widgets
// ─────────────────────────────────────────────────────────────────────────────

class _SidePosterCard extends StatelessWidget {
  const _SidePosterCard({
    required this.width,
    required this.height,
    required this.color,
  });

  final double width;
  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(OnboardingRadius.sideCard),
        border: Border.all(color: OnboardingColors.phoneBorder),
        boxShadow: const [
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 16,
            offset: Offset(0, 8),
          ),
        ],
      ),
    );
  }
}

class _PhoneMockup extends StatelessWidget {
  const _PhoneMockup({
    required this.width,
    required this.height,
    required this.color,
    required this.headerColor,
    required this.label,
  });

  final double width;
  final double height;
  final Color color;
  final Color headerColor;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: OnboardingColors.phoneBorder),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A000000),
            blurRadius: 20,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: height * 0.42,
              color: headerColor,
              alignment: Alignment.center,
              child: const Icon(
                Icons.play_circle_rounded,
                size: 32,
                color: Color(0xFF4A4340),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: OnboardingColors.primaryText,
                    height: 1.3,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SmallBubble extends StatelessWidget {
  const _SmallBubble({required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: OnboardingColors.phoneBorder),
        boxShadow: const [
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Icon(icon, size: 22, color: OnboardingColors.primaryText),
    );
  }
}

class _FeatureChip extends StatelessWidget {
  const _FeatureChip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: OnboardingColors.phoneBorder),
        boxShadow: const [
          BoxShadow(
            color: Color(0x10000000),
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: OnboardingColors.primaryText,
          height: 1.35,
        ),
      ),
    );
  }
}
