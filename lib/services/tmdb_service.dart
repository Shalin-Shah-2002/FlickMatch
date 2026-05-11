import 'dart:convert';
import 'dart:math';

import 'package:http/http.dart' as http;

import '../core/logging/app_logger.dart';
import '../models/preference_card_model.dart';
import '../models/recommendation_item.dart';

class TmdbService {
  TmdbService({http.Client? client}) : _client = client ?? http.Client();

  static const _baseHost = 'api.themoviedb.org';
  static const _imageBaseUrl = 'https://image.tmdb.org/t/p/w500';
  static const _readAccessToken = String.fromEnvironment(
    'TMDB_READ_ACCESS_TOKEN',
  );
  static const _apiKey = String.fromEnvironment('TMDB_API_KEY');

  final http.Client _client;

  bool get isConfigured =>
      _readAccessToken.trim().isNotEmpty || _apiKey.trim().isNotEmpty;

  Future<List<RecommendationItem>> discoverMovies({
    required List<PreferenceCardModel> likedCards,
    required List<PreferenceCardModel> skippedCards,
    int limit = 8,
  }) {
    return AppLogger.runAsync<List<RecommendationItem>>(
      function: 'TmdbService.discoverMovies',
      layer: 'tmdb',
      request: {
        'liked': likedCards.map((card) => card.label).toList(growable: false),
        'skipped': skippedCards
            .map((card) => card.label)
            .toList(growable: false),
        'configured': isConfigured,
      },
      action: () async {
        if (!isConfigured) {
          AppLogger.warn(
            'tmdb_credentials_missing',
            layer: 'tmdb',
            data: const {'expected': 'TMDB_READ_ACCESS_TOKEN or TMDB_API_KEY'},
          );
          return const <RecommendationItem>[];
        }

        final likedGenreIds = _genreIdsFor(likedCards);
        final skippedGenreIds = _genreIdsFor(skippedCards);
        final animeLeaning = likedCards.any(
          (card) => card.label.toLowerCase().contains('anime'),
        );
        final page = max(1, Random().nextInt(4) + 1);

        final query = <String, String>{
          'include_adult': 'false',
          'include_video': 'false',
          'language': 'en-US',
          'page': page.toString(),
          'sort_by': animeLeaning ? 'popularity.desc' : 'vote_average.desc',
          'vote_count.gte': animeLeaning ? '50' : '150',
          if (likedGenreIds.isNotEmpty) 'with_genres': likedGenreIds.join('|'),
          if (skippedGenreIds.isNotEmpty)
            'without_genres': skippedGenreIds.join(','),
          if (animeLeaning) 'with_original_language': 'ja',
          ..._apiKeyQuery,
        };

        final uri = Uri.https(_baseHost, '/3/discover/movie', query);
        final discoverResults = await _fetchMovieResults(
          uri: uri,
          likedCards: likedCards,
          limit: limit,
        );
        if (discoverResults.isNotEmpty) {
          return discoverResults;
        }

        AppLogger.warn(
          'tmdb_discover_empty_falling_back_to_popular',
          layer: 'tmdb',
          data: {'query': query, 'page': page},
        );

        final popularUri = Uri.https(_baseHost, '/3/movie/popular', {
          'language': 'en-US',
          'page': page.toString(),
          ..._apiKeyQuery,
        });
        return _fetchMovieResults(
          uri: popularUri,
          likedCards: likedCards,
          limit: limit,
        );
      },
      responseMapper: (items) => {
        'count': items.length,
        'itemIds': items.map((item) => item.id).toList(growable: false),
      },
    );
  }

  Future<List<RecommendationItem>> _fetchMovieResults({
    required Uri uri,
    required List<PreferenceCardModel> likedCards,
    required int limit,
  }) async {
    AppLogger.info(
      'api_request',
      layer: 'tmdb',
      data: {'method': 'GET', 'path': uri.path, 'query': uri.queryParameters},
    );

    final started = DateTime.now();
    final response = await _client.get(uri, headers: _requestHeaders);

    AppLogger.info(
      'api_response',
      layer: 'tmdb',
      data: {
        'path': uri.path,
        'statusCode': response.statusCode,
        'durationMs': DateTime.now().difference(started).inMilliseconds,
      },
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw StateError(
        'TMDB request failed with status ${response.statusCode}.',
      );
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final rawResults = body['results'] as List<dynamic>? ?? const [];
    return rawResults
        .whereType<Map<String, dynamic>>()
        .where((movie) => (movie['title'] as String? ?? '').isNotEmpty)
        .take(limit)
        .map((movie) => _movieFromTmdb(movie, likedCards))
        .toList(growable: false);
  }

  Map<String, String> get _apiKeyQuery => _readAccessToken.trim().isEmpty
      ? {'api_key': _apiKey}
      : const <String, String>{};

  Map<String, String> get _requestHeaders => {
    'accept': 'application/json',
    if (_readAccessToken.trim().isNotEmpty)
      'Authorization': 'Bearer $_readAccessToken',
  };

  RecommendationItem _movieFromTmdb(
    Map<String, dynamic> movie,
    List<PreferenceCardModel> likedCards,
  ) {
    final genreIds = List<int>.from(movie['genre_ids'] as List<dynamic>? ?? []);
    final genres = genreIds
        .map((id) => _movieGenres[id])
        .whereType<String>()
        .toList(growable: false);
    final releaseDate = movie['release_date'] as String? ?? '';
    final year = releaseDate.length >= 4
        ? int.tryParse(releaseDate.substring(0, 4)) ?? 0
        : 0;
    final posterPath = movie['poster_path'] as String?;
    final likedLabels = likedCards
        .take(3)
        .map((card) => card.label)
        .toList(growable: false);

    return RecommendationItem(
      id: 'tmdb_movie_${movie['id']}',
      title: movie['title'] as String? ?? 'Untitled',
      type: 'Movie',
      year: year,
      rating: (movie['vote_average'] as num? ?? 0).toDouble(),
      reasoning: likedLabels.isEmpty
          ? 'A strong TMDB pick based on broad movie popularity and ratings.'
          : 'Matched your ${likedLabels.join(', ')} swipes with ${genres.take(2).join(' and ')} signals.',
      genres: genres,
      posterUrl: posterPath == null ? null : '$_imageBaseUrl$posterPath',
    );
  }

  Set<int> _genreIdsFor(List<PreferenceCardModel> cards) {
    return cards
        .expand((card) => _genreIdsByPreference[card.id] ?? const <int>{})
        .toSet();
  }
}

const _genreIdsByPreference = <String, Set<int>>{
  'g_action_scifi': {28, 878},
  'g_romance_slice': {10749, 18},
  'g_animation_anime': {16, 14},
  'g_cyberpunk_anime': {16, 878},
  'g_comedy': {35},
  'g_thriller': {53, 9648},
  'g_horror': {27},
  'g_fantasy': {14, 12},
  'g_crime': {80, 18},
  'g_family': {10751, 16},
  'm_deep_emotional': {18},
  'm_light_cozy': {35, 10751},
  'm_dark_gritty': {53, 80},
  'm_epic_worlds': {12, 14, 878},
  'm_mind_bending': {878, 9648},
  'm_high_energy': {28, 12},
  'm_slow_burn': {18, 9648},
  'm_visual_feast': {14, 878, 16},
  'v_neon': {878, 28},
  'v_period': {36, 18},
  'known_interstellar_naruto': {16, 28, 878, 12},
};

const _movieGenres = <int, String>{
  12: 'Adventure',
  14: 'Fantasy',
  16: 'Animation',
  18: 'Drama',
  27: 'Horror',
  28: 'Action',
  35: 'Comedy',
  36: 'History',
  37: 'Western',
  53: 'Thriller',
  80: 'Crime',
  99: 'Documentary',
  878: 'Sci-Fi',
  9648: 'Mystery',
  10402: 'Music',
  10749: 'Romance',
  10751: 'Family',
  10752: 'War',
  10770: 'TV Movie',
};
