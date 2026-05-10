import 'model_converters.dart';

class UserModel {
  const UserModel({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.name,
    this.email,
    this.authId,
    this.onboardingCompleted = false,
  });

  final String id;
  final String? name;
  final String? email;
  final String? authId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool onboardingCompleted;

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? authId,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? onboardingCompleted,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      authId: authId ?? this.authId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'authId': authId,
      'createdAt': timestampFromDateTime(createdAt),
      'updatedAt': timestampFromDateTime(updatedAt),
      'onboardingCompleted': onboardingCompleted,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] as String,
      name: map['name'] as String?,
      email: map['email'] as String?,
      authId: map['authId'] as String?,
      createdAt: dateTimeFromMapValue(map['createdAt']),
      updatedAt: dateTimeFromMapValue(map['updatedAt']),
      onboardingCompleted: map['onboardingCompleted'] as bool? ?? false,
    );
  }
}
