import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../controllers/app_flow_controller.dart';
import '../../controllers/onboarding_controller.dart';
import '../../controllers/recommendations_controller.dart';
import '../../controllers/watchlist_controller.dart';
import '../../models/recommendation_item.dart';
import 'movie_detail_screen.dart';
import '../widgets/flickmatch_bottom_bar.dart';

class ResultsScreen extends ConsumerWidget {
  const ResultsScreen({super.key});

  static const _font = 'Avenir';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recState = ref.watch(recommendationsProvider);
    final items = recState.items;
    final watchlist = ref.watch(watchlistProvider);

    Future<void> shareItem(RecommendationItem item) async {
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

    Future<void> restart() async {
      ref.read(onboardingProvider.notifier).restart();
      ref.read(recommendationsProvider.notifier).reset();
      ref.read(appFlowProvider.notifier).showSwipe();
    }

    return DecoratedBox(
      decoration: const BoxDecoration(color: Color(0xFFFFD1E4)),
      child: Stack(
        children: [
          CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(30, 18, 30, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _ResultsHeader(
                        onBack: restart,
                        onProfile: () =>
                            ref.read(appFlowProvider.notifier).showProfile(),
                      ),
                      const SizedBox(height: 22),
                      const Text(
                        'Top Picks for You',
                        style: TextStyle(
                          color: Color(0xFF202020),
                          fontSize: 31,
                          height: 1.05,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0,
                          fontFamily: _font,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Curated based on your recent cinematic journeys.',
                        style: TextStyle(
                          color: Color(0xFF5A4D52),
                          fontSize: 18,
                          height: 1.28,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 0,
                          fontFamily: _font,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (items.isEmpty)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: Text(
                        'No picks yet. Restart and swipe a few taste cards.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 20,
                          height: 1.3,
                          fontFamily: _font,
                        ),
                      ),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(30, 16, 30, 128),
                  sliver: SliverList.separated(
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 28),
                    itemBuilder: (context, index) {
                      final item = items[index];
                      final saved = watchlist.any((w) => w.id == item.id);

                      return _RecommendationPickCard(
                        item: item,
                        isSaved: saved,
                        matchLabel: _matchLabelFor(item, index),
                        onOpen: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => MovieDetailScreen(item: item),
                            ),
                          );
                        },
                        onToggleSave: () =>
                            ref.read(watchlistProvider.notifier).toggle(item),
                        onShare: () => shareItem(item),
                      );
                    },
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

  String _matchLabelFor(RecommendationItem item, int index) {
    final genres = item.genres;
    if (genres.any((genre) => genre.toLowerCase().contains('animation'))) {
      return 'Vibe Match: Animated Energy';
    }
    if (genres.any((genre) => genre.toLowerCase().contains('sci'))) {
      return 'Visual Match: Epic Scale';
    }
    if (genres.any((genre) => genre.toLowerCase().contains('thriller'))) {
      return 'Story Match: Tension Curve';
    }
    if (genres.any((genre) => genre.toLowerCase().contains('romance'))) {
      return 'Mood Match: Emotional Arc';
    }
    if (index == 0) return 'Vibe Match: Top Signal';
    return 'Story Match: Your Taste';
  }
}

class _ResultsHeader extends StatelessWidget {
  const _ResultsHeader({required this.onBack, required this.onProfile});

  final VoidCallback onBack;
  final VoidCallback onProfile;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          tooltip: 'Back',
          onPressed: onBack,
          icon: const Icon(Icons.arrow_back, size: 27),
        ),
        const Expanded(
          child: Center(
            child: Text(
              'FlickMatch',
              style: TextStyle(
                color: Color(0xFF1C1C1C),
                fontSize: 29,
                fontWeight: FontWeight.w900,
                letterSpacing: 0,
                fontFamily: ResultsScreen._font,
              ),
            ),
          ),
        ),
        IconButton(
          tooltip: 'Profile',
          onPressed: onProfile,
          icon: const Icon(Icons.account_circle_outlined, size: 28),
        ),
      ],
    );
  }
}

class _RecommendationPickCard extends StatelessWidget {
  const _RecommendationPickCard({
    required this.item,
    required this.isSaved,
    required this.matchLabel,
    required this.onOpen,
    required this.onToggleSave,
    required this.onShare,
  });

  final RecommendationItem item;
  final bool isSaved;
  final String matchLabel;
  final VoidCallback onOpen;
  final VoidCallback onToggleSave;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(50),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
              child: _PosterPanel(item: item),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF202020),
                      fontSize: 31,
                      height: 1.05,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0,
                      fontFamily: ResultsScreen._font,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${item.year == 0 ? 'Soon' : item.year} • ${item.type}',
                    style: const TextStyle(
                      color: Color(0xFF5E5558),
                      fontSize: 19,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0,
                      fontFamily: ResultsScreen._font,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE6E0D2),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      matchLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF6A635D),
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0,
                        fontFamily: ResultsScreen._font,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.black,
                            foregroundColor: Colors.white,
                            minimumSize: const Size(0, 58),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(99),
                            ),
                            textStyle: const TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                              fontFamily: ResultsScreen._font,
                            ),
                          ),
                          onPressed: onToggleSave,
                          icon: Icon(
                            isSaved ? Icons.favorite : Icons.favorite_border,
                            size: 27,
                          ),
                          label: Text(isSaved ? 'Saved' : 'Save'),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Material(
                        color: Colors.white,
                        shape: const CircleBorder(
                          side: BorderSide(color: Colors.black, width: 1.6),
                        ),
                        child: IconButton(
                          tooltip: 'Share',
                          onPressed: onShare,
                          icon: const Icon(Icons.share_outlined, size: 28),
                          constraints: const BoxConstraints.tightFor(
                            width: 58,
                            height: 58,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PosterPanel extends StatelessWidget {
  const _PosterPanel({required this.item});

  final RecommendationItem item;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1.48,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (item.posterUrl == null)
              const _FallbackPoster()
            else
              Hero(
                tag: 'poster_${item.id}',
                child: Image.network(
                  item.posterUrl!,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const _FallbackPoster(),
                ),
              ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.02),
                    Colors.black.withValues(alpha: 0.16),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 14,
              top: 14,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.star, color: Colors.black, size: 17),
                    const SizedBox(width: 4),
                    Text(
                      item.rating.toStringAsFixed(1),
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        fontFamily: ResultsScreen._font,
                      ),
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

class _FallbackPoster extends StatelessWidget {
  const _FallbackPoster();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFE78E), Color(0xFFECE8DB), Color(0xFFFFB8DA)],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            left: 28,
            top: 22,
            child: _MiniPoster(color: Color(0xFFFFC2E1), label: 'Pick'),
          ),
          Positioned(
            left: 116,
            top: 18,
            child: _MiniPoster(color: Color(0xFFE8E1CF), label: 'Match'),
          ),
          Positioned(
            right: 28,
            top: 22,
            child: _MiniPoster(color: Color(0xFFBFCB90), label: 'Vibe'),
          ),
        ],
      ),
    );
  }
}

class _MiniPoster extends StatelessWidget {
  const _MiniPoster({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 76,
      height: 138,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white70, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 2,
            style: const TextStyle(
              color: Color(0xFF333333),
              fontSize: 13,
              height: 1,
              fontWeight: FontWeight.w900,
              fontFamily: ResultsScreen._font,
            ),
          ),
          const Spacer(),
          Container(
            height: 18,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(99),
            ),
          ),
        ],
      ),
    );
  }
}
