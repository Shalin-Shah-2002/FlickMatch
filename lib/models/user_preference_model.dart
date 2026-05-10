import 'model_converters.dart';

enum UserPreferenceAction { liked, skipped }

extension UserPreferenceActionValue on UserPreferenceAction {
  String get value => switch (this) {
    UserPreferenceAction.liked => 'liked',
    UserPreferenceAction.skipped => 'skipped',
  };
}

UserPreferenceAction userPreferenceActionFromValue(String? value) {
  return switch (value) {
    'liked' => UserPreferenceAction.liked,
    'skipped' => UserPreferenceAction.skipped,
    _ => UserPreferenceAction.skipped,
  };
}

class UserPreferenceModel {
  const UserPreferenceModel({
    required this.id,
    required this.userId,
    required this.cardId,
    required this.action,
    required this.category,
    required this.createdAt,
  });

  final String id;
  final String userId;
  final String cardId;
  final UserPreferenceAction action;
  final String category;
  final DateTime createdAt;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'cardId': cardId,
      'action': action.value,
      'category': category,
      'createdAt': timestampFromDateTime(createdAt),
    };
  }

  factory UserPreferenceModel.fromMap(Map<String, dynamic> map) {
    return UserPreferenceModel(
      id: map['id'] as String,
      userId: map['userId'] as String,
      cardId: map['cardId'] as String,
      action: userPreferenceActionFromValue(map['action'] as String?),
      category: map['category'] as String? ?? '',
      createdAt: dateTimeFromMapValue(map['createdAt']),
    );
  }
}
