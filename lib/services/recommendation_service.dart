import '../core/logging/app_logger.dart';
import '../models/preference_card_model.dart';
import '../models/recommendation_item.dart';
import 'tmdb_service.dart';

class RecommendationService {
  RecommendationService({TmdbService? tmdbService})
    : _tmdbService = tmdbService ?? TmdbService();

  static const _allowStaticFallback = bool.fromEnvironment(
    'ALLOW_STATIC_RECOMMENDATIONS',
    defaultValue: false,
  );

  final TmdbService _tmdbService;

  Future<List<RecommendationItem>> generateRecommendations({
    required List<PreferenceCardModel> likedCards,
    required List<PreferenceCardModel> skippedCards,
  }) async {
    return AppLogger.runAsync<List<RecommendationItem>>(
      function: 'RecommendationService.generateRecommendations',
      layer: 'recommendation',
      request: {
        'likedCount': likedCards.length,
        'skippedCount': skippedCards.length,
        'tmdbConfigured': _tmdbService.isConfigured,
        'allowStaticFallback': _allowStaticFallback,
        'likedLabels': likedCards
            .map((card) => card.label)
            .toList(growable: false),
      },
      action: () async {
        if (!_tmdbService.isConfigured) {
          if (_allowStaticFallback) {
            AppLogger.warn(
              'tmdb_not_configured_using_static_fallback',
              layer: 'recommendation',
            );
            return _fallbackRecommendations(likedCards);
          }
          throw StateError(
            'TMDB API credentials are missing. Pass TMDB_READ_ACCESS_TOKEN or TMDB_API_KEY via --dart-define.',
          );
        }

        try {
          final tmdbResults = await _tmdbService.discoverMovies(
            likedCards: likedCards,
            skippedCards: skippedCards,
          );
          if (tmdbResults.isNotEmpty) {
            return tmdbResults;
          }
          throw StateError(
            'TMDB returned zero recommendations for the current taste profile.',
          );
        } catch (error, stackTrace) {
          AppLogger.error(
            'tmdb_recommendation_fallback',
            layer: 'recommendation',
            error: error,
            stackTrace: stackTrace,
          );
          if (!_allowStaticFallback) {
            rethrow;
          }
        }

        return _fallbackRecommendations(likedCards);
      },
      responseMapper: (items) => {
        'count': items.length,
        'itemIds': items.map((item) => item.id).toList(growable: false),
      },
    );
  }

  List<RecommendationItem> _fallbackRecommendations(
    List<PreferenceCardModel> likedCards,
  ) {
    return AppLogger.runSync<List<RecommendationItem>>(
      function: 'RecommendationService._fallbackRecommendations',
      layer: 'recommendation',
      request: {
        'likedLabels': likedCards
            .map((card) => card.label)
            .toList(growable: false),
      },
      action: () {
        final likedText = likedCards
            .map((card) => card.label.toLowerCase())
            .join(' ');
        final ranked = [..._fallbackPool]
          ..sort((a, b) {
            final byScore = _scoreFallback(
              b,
              likedText,
            ).compareTo(_scoreFallback(a, likedText));
            if (byScore != 0) return byScore;
            return b.rating.compareTo(a.rating);
          });

        return ranked.take(8).toList(growable: false);
      },
      responseMapper: (items) => {'count': items.length, 'source': 'fallback'},
    );
  }

  int _scoreFallback(RecommendationItem item, String likedText) {
    final searchable =
        '${item.title} ${item.genres.join(' ')} ${item.reasoning}'
            .toLowerCase();
    return likedText
        .split(' ')
        .where((token) => token.length > 3 && searchable.contains(token))
        .length;
  }
}

const _fallbackPool = <RecommendationItem>[
  RecommendationItem(
    id: 'fallback_m1',
    title: 'Everything Everywhere All at Once',
    type: 'Movie',
    year: 2022,
    rating: 7.8,
    reasoning: 'Creative genre blend with emotional depth and high energy.',
    genres: ['Sci-Fi', 'Comedy', 'Drama'],
    watchPlatforms: ['Prime Video'],
  ),
  RecommendationItem(
    id: 'fallback_m2',
    title: 'Spider-Man: Into the Spider-Verse',
    type: 'Movie',
    year: 2018,
    rating: 8.4,
    reasoning: 'Animated, kinetic, colorful, and emotionally sharp.',
    genres: ['Animation', 'Action', 'Adventure'],
    watchPlatforms: ['Netflix'],
  ),
  RecommendationItem(
    id: 'fallback_m3',
    title: 'Blade Runner 2049',
    type: 'Movie',
    year: 2017,
    rating: 8.0,
    reasoning: 'Neon sci-fi atmosphere with a slow-burn mystery spine.',
    genres: ['Sci-Fi', 'Thriller'],
    watchPlatforms: ['Apple TV'],
  ),
  RecommendationItem(
    id: 'fallback_m4',
    title: 'The Grand Budapest Hotel',
    type: 'Movie',
    year: 2014,
    rating: 8.1,
    reasoning: 'Bright, stylized comedy with precise visual rhythm.',
    genres: ['Comedy', 'Adventure'],
    watchPlatforms: ['Disney+'],
  ),
  RecommendationItem(
    id: 'fallback_m5',
    title: 'Your Name',
    type: 'Movie',
    year: 2016,
    rating: 8.4,
    reasoning: 'Romantic animation with dreamlike fantasy and big emotion.',
    genres: ['Animation', 'Romance', 'Fantasy'],
    watchPlatforms: ['Crunchyroll'],
  ),
  RecommendationItem(
    id: 'fallback_m6',
    title: 'Mad Max: Fury Road',
    type: 'Movie',
    year: 2015,
    rating: 7.6,
    reasoning: 'Relentless action, bold worldbuilding, and visual momentum.',
    genres: ['Action', 'Adventure', 'Sci-Fi'],
    watchPlatforms: ['Max'],
  ),
  RecommendationItem(
    id: 'fallback_m7',
    title: 'Arrival',
    type: 'Movie',
    year: 2016,
    rating: 7.6,
    reasoning: 'Emotional sci-fi with mystery, language, and quiet scale.',
    genres: ['Sci-Fi', 'Drama', 'Mystery'],
    watchPlatforms: ['Paramount+'],
  ),
  RecommendationItem(
    id: 'fallback_m8',
    title: 'Parasite',
    type: 'Movie',
    year: 2019,
    rating: 8.5,
    reasoning: 'Darkly funny thriller with sharp social tension.',
    genres: ['Drama', 'Thriller'],
    watchPlatforms: ['Hulu'],
  ),
];
