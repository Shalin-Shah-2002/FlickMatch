import 'model_converters.dart';

class AppSettingsModel {
  const AppSettingsModel({
    required this.id,
    required this.userId,
    this.themeMode = 'system',
    this.onboardingCompleted = false,
    this.lastOpenedScreen,
    this.lastSyncAt,
  });

  final String id;
  final String userId;
  final String themeMode;
  final bool onboardingCompleted;
  final String? lastOpenedScreen;
  final DateTime? lastSyncAt;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'themeMode': themeMode,
      'onboardingCompleted': onboardingCompleted,
      'lastOpenedScreen': lastOpenedScreen,
      'lastSyncAt': lastSyncAt == null
          ? null
          : timestampFromDateTime(lastSyncAt!),
    };
  }

  factory AppSettingsModel.fromMap(Map<String, dynamic> map) {
    return AppSettingsModel(
      id: map['id'] as String,
      userId: map['userId'] as String,
      themeMode: map['themeMode'] as String? ?? 'system',
      onboardingCompleted: map['onboardingCompleted'] as bool? ?? false,
      lastOpenedScreen: map['lastOpenedScreen'] as String?,
      lastSyncAt: map['lastSyncAt'] == null
          ? null
          : dateTimeFromMapValue(map['lastSyncAt']),
    );
  }
}
