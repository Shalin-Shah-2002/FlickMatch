import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../controllers/app_flow_controller.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/onboarding_controller.dart';
import '../../controllers/recommendations_controller.dart';
import '../../controllers/watchlist_controller.dart';
import '../../models/preference_card_model.dart';
import '../../models/recommendation_item.dart';
import '../widgets/flickmatch_bottom_bar.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  static const _font = 'Avenir';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authUser = ref.watch(firebaseAuthStateProvider).valueOrNull;
    final taste = ref.watch(onboardingProvider);
    final watchlist = ref.watch(watchlistProvider);

    final displayName = _displayName(authUser?.displayName, authUser?.email);
    final email = authUser?.email ?? 'guest@flickmatch.app';
    final topGenres = _topGenres(taste.likedCards, watchlist);

    Future<void> retakeQuiz() async {
      ref.read(onboardingProvider.notifier).restart();
      ref.read(recommendationsProvider.notifier).reset();
      ref.read(appFlowProvider.notifier).showSwipe();
    }

    Future<void> logout() async {
      await ref.read(authProvider.notifier).signOut();
      ref.read(recommendationsProvider.notifier).reset();
      ref.read(onboardingProvider.notifier).restart();
      ref.read(appFlowProvider.notifier).showSwipe();
    }

    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFEEDCEF), Color(0xFFFAFAFA), Color(0xFFF4F1E8)],
          stops: [0, 0.34, 1],
        ),
      ),
      child: Stack(
        children: [
          CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _ProfileHeader(),
                    const SizedBox(height: 44),
                    Center(
                      child: Column(
                        children: [
                          const _ProfileAvatar(),
                          const SizedBox(height: 26),
                          Text(
                            displayName,
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFF202020),
                              fontSize: 34,
                              height: 1.05,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0,
                              fontFamily: _font,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            email,
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFF5F565A),
                              fontSize: 19,
                              fontWeight: FontWeight.w500,
                              letterSpacing: 0,
                              fontFamily: _font,
                            ),
                          ),
                          const SizedBox(height: 38),
                          FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.black,
                              foregroundColor: Colors.white,
                              minimumSize: const Size(168, 58),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(99),
                              ),
                              textStyle: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                                fontFamily: _font,
                              ),
                            ),
                            onPressed: () {},
                            child: const Text('Edit Profile'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 62),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 30),
                      child: Text(
                        'Your Taste',
                        style: TextStyle(
                          color: Color(0xFF202020),
                          fontSize: 30,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 0,
                          fontFamily: _font,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 30),
                      child: _TopGenresCard(genres: topGenres),
                    ),
                    const SizedBox(height: 26),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 30),
                      child: _WatchlistActivityCard(count: watchlist.length),
                    ),
                    const SizedBox(height: 54),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 30),
                      child: Column(
                        children: [
                          _ProfileActionTile(
                            icon: Icons.quiz_outlined,
                            label: 'Retake Quiz',
                            iconBackground: const Color(0xFFE8E1CF),
                            onTap: retakeQuiz,
                          ),
                          const SizedBox(height: 16),
                          _ProfileActionTile(
                            icon: Icons.settings_outlined,
                            label: 'Settings',
                            iconBackground: const Color(0xFFEDEDED),
                            onTap: () {},
                          ),
                          const SizedBox(height: 16),
                          _ProfileActionTile(
                            icon: Icons.shield_outlined,
                            label: 'Privacy',
                            iconBackground: const Color(0xFFEDEDED),
                            onTap: () {},
                          ),
                          const SizedBox(height: 24),
                          _ProfileActionTile(
                            icon: Icons.logout,
                            label: 'Logout',
                            iconBackground: const Color(0xFFFFA7A7),
                            background: const Color(0xFFFFD2D0),
                            foreground: const Color(0xFFB00018),
                            onTap: logout,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 128),
                  ],
                ),
              ),
            ],
          ),
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: FlickmatchBottomBar(),
          ),
        ],
      ),
    );
  }

  static String _displayName(String? name, String? email) {
    final trimmed = name?.trim();
    if (trimmed != null && trimmed.isNotEmpty) {
      return trimmed;
    }
    final localPart = email?.split('@').first.trim();
    if (localPart != null && localPart.isNotEmpty) {
      return localPart
          .split(RegExp(r'[._-]+'))
          .where((part) => part.isNotEmpty)
          .map((part) => '${part[0].toUpperCase()}${part.substring(1)}')
          .join(' ');
    }
    return 'Movie Lover';
  }

  static List<_GenreStat> _topGenres(
    List<PreferenceCardModel> likedCards,
    List<RecommendationItem> watchlist,
  ) {
    final counts = <String, int>{};

    for (final card in likedCards) {
      final label = card.label.toUpperCase();
      if (label.contains('ANIME')) counts['ANIME'] = (counts['ANIME'] ?? 0) + 3;
      if (label.contains('SCI')) counts['SCI-FI'] = (counts['SCI-FI'] ?? 0) + 3;
      if (label.contains('EMOTIONAL') || label.contains('DRAMA')) {
        counts['DRAMA'] = (counts['DRAMA'] ?? 0) + 2;
      }
      if (label.contains('ACTION')) {
        counts['ACTION'] = (counts['ACTION'] ?? 0) + 2;
      }
    }

    for (final item in watchlist) {
      for (final genre in item.genres) {
        final normalized = genre.toUpperCase().replaceAll('SCI-FI', 'SCI-FI');
        if (normalized.contains('ANIMATION')) {
          counts['ANIME'] = (counts['ANIME'] ?? 0) + 1;
        } else if (normalized.contains('SCI')) {
          counts['SCI-FI'] = (counts['SCI-FI'] ?? 0) + 1;
        } else if (normalized.contains('DRAMA')) {
          counts['DRAMA'] = (counts['DRAMA'] ?? 0) + 1;
        } else if (normalized.contains('ACTION')) {
          counts['ACTION'] = (counts['ACTION'] ?? 0) + 1;
        }
      }
    }

    final defaults = <_GenreStat>[
      _GenreStat('ANIME', counts['ANIME'] ?? 5),
      _GenreStat('SCI-FI', counts['SCI-FI'] ?? 4),
      _GenreStat('DRAMA', counts['DRAMA'] ?? 3),
      _GenreStat('ACTION', counts['ACTION'] ?? 2),
    ];

    return defaults;
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 70,
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 22),
      child: Row(
        children: [
          const SizedBox(width: 48),
          const Expanded(
            child: Center(
              child: Text(
                'FlickMatch',
                style: TextStyle(
                  color: Color(0xFF1C1C1C),
                  fontSize: 34,
                  height: 1,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0,
                  fontFamily: ProfileScreen._font,
                ),
              ),
            ),
          ),
          const SizedBox(
            width: 48,
            child: Center(child: Icon(Icons.account_circle_outlined, size: 30)),
          ),
        ],
      ),
    );
  }
}

class _ProfileAvatar extends StatelessWidget {
  const _ProfileAvatar();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 154,
      height: 154,
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFFFFD9EA),
        border: Border.all(color: const Color(0xFFF8B9D3), width: 4),
      ),
      child: ClipOval(
        child: Stack(
          fit: StackFit.expand,
          children: const [
            DecoratedBox(decoration: BoxDecoration(color: Color(0xFFFFF3DF))),
            Positioned(
              left: 8,
              top: 26,
              child: _TinyPhone(color: Color(0xFFFFE377), rotation: -0.06),
            ),
            Positioned(
              left: 52,
              top: 10,
              child: _TinyPhone(color: Color(0xFFE8E1CF), rotation: 0.02),
            ),
            Positioned(
              right: 8,
              top: 28,
              child: _TinyPhone(color: Color(0xFFFFB8D9), rotation: 0.06),
            ),
          ],
        ),
      ),
    );
  }
}

class _TinyPhone extends StatelessWidget {
  const _TinyPhone({required this.color, required this.rotation});

  final Color color;
  final double rotation;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: rotation,
      child: Container(
        width: 42,
        height: 86,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.black87, width: 2),
        ),
        child: Column(
          children: [
            const SizedBox(height: 5),
            Container(
              width: 20,
              height: 6,
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
            const Spacer(),
            Icon(Icons.movie_filter_outlined, size: 20, color: Colors.black54),
            const Spacer(),
            Container(
              margin: const EdgeInsets.all(5),
              height: 9,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.62),
                borderRadius: BorderRadius.circular(99),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopGenresCard extends StatelessWidget {
  const _TopGenresCard({required this.genres});

  final List<_GenreStat> genres;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 300,
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(32, 32, 32, 28),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F1F1),
        borderRadius: BorderRadius.circular(40),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Top Genres',
            style: TextStyle(
              color: Color(0xFF202020),
              fontSize: 21,
              fontWeight: FontWeight.w900,
              letterSpacing: 0,
              fontFamily: ProfileScreen._font,
            ),
          ),
          const Spacer(),
          SizedBox(
            height: 166,
            child: CustomPaint(
              painter: _GenreBarsPainter(genres),
              child: const SizedBox.expand(),
            ),
          ),
        ],
      ),
    );
  }
}

class _WatchlistActivityCard extends StatelessWidget {
  const _WatchlistActivityCard({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 300,
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(32, 32, 32, 28),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F1F1),
        borderRadius: BorderRadius.circular(40),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Watchlist Activity',
            style: TextStyle(
              color: Color(0xFF202020),
              fontSize: 21,
              fontWeight: FontWeight.w900,
              letterSpacing: 0,
              fontFamily: ProfileScreen._font,
            ),
          ),
          const Spacer(),
          SizedBox(
            height: 164,
            child: CustomPaint(
              painter: _ActivityLinePainter(count),
              child: const SizedBox.expand(),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileActionTile extends StatelessWidget {
  const _ProfileActionTile({
    required this.icon,
    required this.label,
    required this.iconBackground,
    required this.onTap,
    this.background = Colors.white,
    this.foreground = const Color(0xFF202020),
  });

  final IconData icon;
  final String label;
  final Color iconBackground;
  final Color background;
  final Color foreground;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: background,
      borderRadius: BorderRadius.circular(40),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 88,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: iconBackground,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: foreground, size: 30),
                ),
                const SizedBox(width: 24),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      color: foreground,
                      fontSize: 21,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0,
                      fontFamily: ProfileScreen._font,
                    ),
                  ),
                ),
                if (label != 'Logout')
                  Icon(Icons.chevron_right, color: foreground, size: 31),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GenreStat {
  const _GenreStat(this.label, this.value);

  final String label;
  final int value;
}

class _GenreBarsPainter extends CustomPainter {
  const _GenreBarsPainter(this.genres);

  final List<_GenreStat> genres;

  @override
  void paint(Canvas canvas, Size size) {
    final axisPaint = Paint()
      ..color = const Color(0xFFD1D1D1)
      ..strokeWidth = 1.2;
    canvas.drawLine(
      Offset(0, size.height - 24),
      Offset(size.width, size.height - 24),
      axisPaint,
    );

    final maxValue = genres.map((genre) => genre.value).fold<int>(1, math.max);
    final barPaint = Paint()..color = const Color(0xFFA7788F);
    final labelPainter = TextPainter(textDirection: TextDirection.ltr);
    final gap = size.width / genres.length;

    for (var i = 0; i < genres.length; i++) {
      final genre = genres[i];
      final centerX = (gap * i) + (gap / 2);
      final barHeight = (genre.value / maxValue) * (size.height - 64);
      final rect = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(centerX, size.height - 25 - (barHeight / 2)),
          width: 34,
          height: math.max(10, barHeight),
        ),
        const Radius.circular(16),
      );
      barPaint.color = const Color(
        0xFFA7788F,
      ).withValues(alpha: 0.28 + i * 0.12);
      canvas.drawRRect(rect, barPaint);

      labelPainter.text = TextSpan(
        text: genre.label,
        style: const TextStyle(
          color: Color(0xFF5E595B),
          fontSize: 12,
          fontWeight: FontWeight.w700,
          fontFamily: ProfileScreen._font,
        ),
      );
      labelPainter.layout(maxWidth: gap);
      labelPainter.paint(
        canvas,
        Offset(centerX - labelPainter.width / 2, size.height - 18),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _GenreBarsPainter oldDelegate) {
    return oldDelegate.genres != genres;
  }
}

class _ActivityLinePainter extends CustomPainter {
  const _ActivityLinePainter(this.count);

  final int count;

  @override
  void paint(Canvas canvas, Size size) {
    final shadowPaint = Paint()
      ..color = const Color(0xFFF2D8E3).withValues(alpha: 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 26
      ..strokeCap = StrokeCap.round;
    final linePaint = Paint()
      ..color = const Color(0xFFA7788F)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;
    final dotPaint = Paint()..color = const Color(0xFFA7788F);

    final bump = math.min(36.0, count * 4.0);
    final path = Path()
      ..moveTo(0, size.height * 0.74)
      ..cubicTo(
        size.width * 0.20,
        size.height * 0.72,
        size.width * 0.28,
        size.height * 0.20,
        size.width * 0.46,
        size.height * 0.33,
      )
      ..cubicTo(
        size.width * 0.58,
        size.height * 0.43 + bump / 8,
        size.width * 0.68,
        size.height * 0.20,
        size.width,
        size.height * 0.22 + bump / 12,
      );

    canvas.drawPath(path, shadowPaint);
    canvas.drawPath(path, linePaint);

    for (final point in [
      Offset(0, size.height * 0.74),
      Offset(size.width * 0.48, size.height * 0.34),
      Offset(size.width, size.height * 0.22 + bump / 12),
    ]) {
      canvas.drawCircle(point, 12, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _ActivityLinePainter oldDelegate) {
    return oldDelegate.count != count;
  }
}
