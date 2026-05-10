import 'model_converters.dart';

class FeedbackModel {
  const FeedbackModel({
    required this.id,
    required this.userId,
    required this.recommendationId,
    required this.createdAt,
    this.rating,
    this.thumbsUp,
    this.comment,
  });

  final String id;
  final String userId;
  final String recommendationId;
  final int? rating;
  final bool? thumbsUp;
  final String? comment;
  final DateTime createdAt;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'recommendationId': recommendationId,
      'rating': rating,
      'thumbsUp': thumbsUp,
      'comment': comment,
      'createdAt': timestampFromDateTime(createdAt),
    };
  }

  factory FeedbackModel.fromMap(Map<String, dynamic> map) {
    return FeedbackModel(
      id: map['id'] as String,
      userId: map['userId'] as String,
      recommendationId: map['recommendationId'] as String,
      rating: map['rating'] as int?,
      thumbsUp: map['thumbsUp'] as bool?,
      comment: map['comment'] as String?,
      createdAt: dateTimeFromMapValue(map['createdAt']),
    );
  }
}
