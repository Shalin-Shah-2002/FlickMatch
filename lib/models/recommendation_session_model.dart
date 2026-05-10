import 'model_converters.dart';

class RecommendationSessionModel {
  const RecommendationSessionModel({
    required this.id,
    required this.userId,
    required this.createdAt,
    required this.status,
    this.sourceVersion,
    this.inputSummary,
  });

  final String id;
  final String userId;
  final DateTime createdAt;
  final String? sourceVersion;
  final String? inputSummary;
  final String status;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'createdAt': timestampFromDateTime(createdAt),
      'sourceVersion': sourceVersion,
      'inputSummary': inputSummary,
      'status': status,
    };
  }

  factory RecommendationSessionModel.fromMap(Map<String, dynamic> map) {
    return RecommendationSessionModel(
      id: map['id'] as String,
      userId: map['userId'] as String,
      createdAt: dateTimeFromMapValue(map['createdAt']),
      sourceVersion: map['sourceVersion'] as String?,
      inputSummary: map['inputSummary'] as String?,
      status: map['status'] as String? ?? 'completed',
    );
  }
}
