import 'dart:convert';

class RecommendationItem {
  const RecommendationItem({
    required this.id,
    required this.title,
    required this.type,
    required this.year,
    required this.rating,
    required this.reasoning,
    required this.genres,
    this.sessionId,
    this.posterUrl,
    this.trailerUrl,
    this.watchPlatforms = const [],
  });

  final String id;
  final String? sessionId;
  final String title;
  final String type;
  final int year;
  final double rating;
  final String reasoning;
  final List<String> genres;
  final String? posterUrl;
  final String? trailerUrl;
  final List<String> watchPlatforms;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'sessionId': sessionId,
      'title': title,
      'type': type,
      'year': year,
      'rating': rating,
      'reasoning': reasoning,
      'genres': genres,
      'posterUrl': posterUrl,
      'trailerUrl': trailerUrl,
      'watchPlatforms': watchPlatforms,
    };
  }

  factory RecommendationItem.fromMap(Map<String, dynamic> map) {
    return RecommendationItem(
      id: map['id'] as String,
      sessionId: map['sessionId'] as String?,
      title: map['title'] as String,
      type: map['type'] as String,
      year: map['year'] as int? ?? 0,
      rating: (map['rating'] as num? ?? 0).toDouble(),
      reasoning: map['reasoning'] as String? ?? '',
      genres: List<String>.from(map['genres'] as List<dynamic>? ?? const []),
      posterUrl: map['posterUrl'] as String?,
      trailerUrl: map['trailerUrl'] as String?,
      watchPlatforms: List<String>.from(
        map['watchPlatforms'] as List<dynamic>? ?? const [],
      ),
    );
  }

  String toJson() => jsonEncode(toMap());

  factory RecommendationItem.fromJson(String source) =>
      RecommendationItem.fromMap(jsonDecode(source) as Map<String, dynamic>);
}
