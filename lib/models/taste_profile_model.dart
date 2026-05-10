import 'model_converters.dart';

class TasteProfileModel {
  const TasteProfileModel({
    required this.id,
    required this.userId,
    required this.updatedAt,
    this.favoriteGenres = const [],
    this.favoriteMoods = const [],
    this.knownTitles = const [],
  });

  final String id;
  final String userId;
  final List<String> favoriteGenres;
  final List<String> favoriteMoods;
  final List<String> knownTitles;
  final DateTime updatedAt;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'favoriteGenres': favoriteGenres,
      'favoriteMoods': favoriteMoods,
      'knownTitles': knownTitles,
      'updatedAt': timestampFromDateTime(updatedAt),
    };
  }

  factory TasteProfileModel.fromMap(Map<String, dynamic> map) {
    return TasteProfileModel(
      id: map['id'] as String,
      userId: map['userId'] as String,
      favoriteGenres: stringListFromMapValue(map['favoriteGenres']),
      favoriteMoods: stringListFromMapValue(map['favoriteMoods']),
      knownTitles: stringListFromMapValue(map['knownTitles']),
      updatedAt: dateTimeFromMapValue(map['updatedAt']),
    );
  }
}
