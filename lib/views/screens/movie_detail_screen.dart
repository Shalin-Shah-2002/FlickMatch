import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../controllers/watchlist_controller.dart';
import '../../models/recommendation_item.dart';
import '../widgets/flickmatch_bottom_bar.dart';

class MovieDetailScreen extends ConsumerWidget {
  const MovieDetailScreen({super.key, required this.item});

  static const _font = 'Avenir';

  final RecommendationItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved = ref.watch(watchlistProvider).any((w) => w.id == item.id);

    Future<void> shareMovie() async {
      final payload =
          'FlickMatch Pick\n\n${item.title} (${item.type}, ${item.year})\n${item.reasoning}';

      try {
        await Share.share(payload);
      } catch (_) {
        await Clipboard.setData(ClipboardData(text: payload));
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Copied recommendation to clipboard.'),
            ),
          );
        }
      }
    }

    return Scaffold(
      backgroundColor: const Color(0xFFFFD1E4),
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _DetailTopBar(onShare: shareMovie),
                      _HeroArtwork(item: item),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(30, 24, 30, 0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.black,
                                fontSize: 31,
                                height: 1.05,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0,
                                fontFamily: _font,
                              ),
                            ),
                            const SizedBox(height: 14),
                            _MetaChips(item: item),
                            const SizedBox(height: 18),
                            Text(
                              item.genres.isEmpty
                                  ? item.type
                                  : item.genres.take(4).join(', '),
                              style: const TextStyle(
                                color: Color(0xFF594E53),
                                fontSize: 18,
                                height: 1.25,
                                fontWeight: FontWeight.w500,
                                letterSpacing: 0,
                                fontFamily: _font,
                              ),
                            ),
                            const SizedBox(height: 42),
                            _ScoreCard(score: item.rating),
                            const SizedBox(height: 70),
                            const Text(
                              'Why it matched',
                              style: TextStyle(
                                color: Colors.black,
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0,
                                fontFamily: _font,
                              ),
                            ),
                            const SizedBox(height: 24),
                            Text(
                              _reasoningText(item),
                              style: const TextStyle(
                                color: Color(0xFF594E53),
                                fontSize: 19,
                                height: 1.48,
                                fontWeight: FontWeight.w500,
                                letterSpacing: 0,
                                fontFamily: _font,
                              ),
                            ),
                            const SizedBox(height: 70),
                            SizedBox(
                              width: double.infinity,
                              child: FilledButton.icon(
                                style: FilledButton.styleFrom(
                                  backgroundColor: Colors.black,
                                  foregroundColor: Colors.white,
                                  minimumSize: const Size(0, 68),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(99),
                                  ),
                                  textStyle: const TextStyle(
                                    fontSize: 19,
                                    fontWeight: FontWeight.w900,
                                    fontFamily: _font,
                                  ),
                                ),
                                onPressed: () => ref
                                    .read(watchlistProvider.notifier)
                                    .toggle(item),
                                icon: Icon(
                                  saved
                                      ? Icons.bookmark
                                      : Icons.bookmark_border,
                                  size: 25,
                                ),
                                label: Text(
                                  saved
                                      ? 'Saved to Watchlist'
                                      : 'Save to Watchlist',
                                ),
                              ),
                            ),
                            const SizedBox(height: 122),
                          ],
                        ),
                      ),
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
      ),
    );
  }

  static String _reasoningText(RecommendationItem item) {
    final genrePhrase = item.genres.take(3).join(', ').toLowerCase();
    final base = item.reasoning.trim();
    if (base.isNotEmpty) {
      return '$base The match score also reflects your recent swipes toward ${genrePhrase.isEmpty ? item.type.toLowerCase() : genrePhrase} stories.';
    }
    return 'This pick lines up with your recent taste profile through its tone, genre signals, and audience rating.';
  }
}

class _DetailTopBar extends StatelessWidget {
  const _DetailTopBar({required this.onShare});

  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 10, 24, 10),
      child: Row(
        children: [
          _CircleIconButton(
            tooltip: 'Back',
            icon: Icons.arrow_back,
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          const Spacer(),
          _CircleIconButton(
            tooltip: 'Share',
            icon: Icons.share_outlined,
            onPressed: onShare,
          ),
          const SizedBox(width: 14),
          _CircleIconButton(
            tooltip: 'More',
            icon: Icons.more_vert,
            onPressed: () {},
          ),
        ],
      ),
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  const _CircleIconButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.74),
      shape: const CircleBorder(),
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        icon: Icon(icon, color: Colors.black, size: 28),
        constraints: const BoxConstraints.tightFor(width: 54, height: 54),
      ),
    );
  }
}

class _HeroArtwork extends StatelessWidget {
  const _HeroArtwork({required this.item});

  final RecommendationItem item;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 470,
      width: double.infinity,
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(44)),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Hero(
              tag: 'poster_${item.id}',
              child: item.posterUrl == null
                  ? const _FallbackDetailArt()
                  : Image.network(
                      item.posterUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const _FallbackDetailArt(),
                    ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.white.withValues(alpha: 0.08),
                    const Color(0xFFFFD1E4).withValues(alpha: 0.18),
                    const Color(0xFFFFD1E4).withValues(alpha: 0.92),
                  ],
                  stops: const [0.0, 0.58, 1.0],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetaChips extends StatelessWidget {
  const _MetaChips({required this.item});

  final RecommendationItem item;

  @override
  Widget build(BuildContext context) {
    final year = item.year == 0 ? 'Soon' : item.year.toString();
    final rating = item.rating <= 0 ? 'NR' : item.rating.toStringAsFixed(1);

    return Wrap(
      spacing: 12,
      runSpacing: 10,
      children: [
        _MetaChip(label: year),
        _MetaChip(label: item.type),
        _MetaChip(label: '$rating Match'),
      ],
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Color(0xFF5A5054),
          fontSize: 15,
          fontWeight: FontWeight.w700,
          letterSpacing: 0,
          fontFamily: MovieDetailScreen._font,
        ),
      ),
    );
  }
}

class _ScoreCard extends StatelessWidget {
  const _ScoreCard({required this.score});

  final double score;

  @override
  Widget build(BuildContext context) {
    final normalizedScore = (score / 10).clamp(0.0, 1.0);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 34),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(48),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 82,
            height: 82,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CircularProgressIndicator(
                  value: normalizedScore,
                  strokeWidth: 8,
                  backgroundColor: const Color(0xFFE8E1D4),
                  color: Colors.black,
                ),
                Center(
                  child: Text(
                    score <= 0 ? '--' : score.toStringAsFixed(1),
                    style: const TextStyle(
                      color: Colors.black,
                      fontSize: 27,
                      fontWeight: FontWeight.w900,
                      fontFamily: MovieDetailScreen._font,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 28),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Match Score',
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0,
                    fontFamily: MovieDetailScreen._font,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Based on your tastes',
                  style: TextStyle(
                    color: Color(0xFF5A5054),
                    fontSize: 17,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0,
                    fontFamily: MovieDetailScreen._font,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FallbackDetailArt extends StatelessWidget {
  const _FallbackDetailArt();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFF7E8), Color(0xFFFFC6DF), Color(0xFFE9E0CF)],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: 64,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                width: 130,
                height: 34,
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.82),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
          ),
          Positioned(
            top: 156,
            left: 0,
            right: 0,
            child: Center(
              child: SizedBox(
                width: 250,
                height: 250,
                child: CustomPaint(painter: _ScoreRingPainter()),
              ),
            ),
          ),
          const Positioned(
            top: 246,
            left: 0,
            right: 0,
            child: Center(
              child: Text(
                '8.8',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFF262224),
                  fontSize: 72,
                  height: 1,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0,
                  fontFamily: MovieDetailScreen._font,
                ),
              ),
            ),
          ),
          Positioned(
            left: 30,
            right: 30,
            bottom: 72,
            child: Container(
              height: 86,
              decoration: BoxDecoration(
                color: const Color(0xFFFFB8DA),
                borderRadius: BorderRadius.circular(26),
              ),
              child: const Center(
                child: Icon(Icons.favorite, color: Colors.white54, size: 48),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ScoreRingPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2.5;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 30;

    final colors = [
      const Color(0xFFEECF66),
      const Color(0xFFAFC176),
      const Color(0xFFF1A5CF),
      const Color(0xFFBBCBE7),
    ];
    final starts = [-1.35, -0.05, 1.05, 2.18];

    for (var i = 0; i < colors.length; i++) {
      paint.color = colors[i];
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        starts[i],
        0.72,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
