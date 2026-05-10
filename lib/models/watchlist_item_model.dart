import 'model_converters.dart';

class WatchlistItemModel {
  const WatchlistItemModel({
    required this.id,
    required this.userId,
    required this.recommendationId,
    required this.savedAt,
    this.note,
    this.tags = const [],
  });

  final String id;
  final String userId;
  final String recommendationId;
  final DateTime savedAt;
  final String? note;
  final List<String> tags;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'recommendationId': recommendationId,
      'savedAt': timestampFromDateTime(savedAt),
      'note': note,
      'tags': tags,
    };
  }

  factory WatchlistItemModel.fromMap(Map<String, dynamic> map) {
    return WatchlistItemModel(
      id: map['id'] as String,
      userId: map['userId'] as String,
      recommendationId: map['recommendationId'] as String,
      savedAt: dateTimeFromMapValue(map['savedAt']),
      note: map['note'] as String?,
      tags: stringListFromMapValue(map['tags']),
    );
  }
}
