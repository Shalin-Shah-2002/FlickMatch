import 'package:flutter/material.dart';

class PreferenceCardModel {
  const PreferenceCardModel({
    required this.id,
    required this.label,
    required this.description,
    required this.icon,
    required this.category,
    this.iconKey,
  });

  final String id;
  final String label;
  final String description;
  final IconData icon;
  final String category;
  final String? iconKey;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'label': label,
      'description': description,
      'iconKey': iconKey ?? _iconKeyForIcon(icon),
      'category': category,
    };
  }

  factory PreferenceCardModel.fromMap(Map<String, dynamic> map) {
    final iconKey = map['iconKey'] as String?;
    return PreferenceCardModel(
      id: map['id'] as String,
      label: map['label'] as String,
      description: map['description'] as String? ?? '',
      icon: _iconForKey(iconKey),
      iconKey: iconKey,
      category: map['category'] as String? ?? '',
    );
  }

  static IconData _iconForKey(String? key) {
    return switch (key) {
      'rocket_launch' => Icons.rocket_launch,
      'favorite' => Icons.favorite,
      'psychology_alt' => Icons.psychology_alt,
      'local_movies' => Icons.local_movies,
      'dark_mode' => Icons.dark_mode,
      'memory' => Icons.memory,
      'animation' => Icons.animation,
      'theater_comedy' => Icons.theater_comedy,
      'search' => Icons.search,
      'nights_stay' => Icons.nights_stay,
      'auto_awesome' => Icons.auto_awesome,
      'policy' => Icons.policy,
      'family_restroom' => Icons.family_restroom,
      'wb_sunny' => Icons.wb_sunny,
      'public' => Icons.public,
      'psychology' => Icons.psychology,
      'flash_on' => Icons.flash_on,
      'hourglass_bottom' => Icons.hourglass_bottom,
      'palette' => Icons.palette,
      'electric_bolt' => Icons.electric_bolt,
      'account_balance' => Icons.account_balance,
      _ => Icons.movie_creation_outlined,
    };
  }

  static String _iconKeyForIcon(IconData icon) {
    if (icon == Icons.rocket_launch) return 'rocket_launch';
    if (icon == Icons.favorite) return 'favorite';
    if (icon == Icons.psychology_alt) return 'psychology_alt';
    if (icon == Icons.local_movies) return 'local_movies';
    if (icon == Icons.dark_mode) return 'dark_mode';
    if (icon == Icons.memory) return 'memory';
    if (icon == Icons.animation) return 'animation';
    if (icon == Icons.theater_comedy) return 'theater_comedy';
    if (icon == Icons.search) return 'search';
    if (icon == Icons.nights_stay) return 'nights_stay';
    if (icon == Icons.auto_awesome) return 'auto_awesome';
    if (icon == Icons.policy) return 'policy';
    if (icon == Icons.family_restroom) return 'family_restroom';
    if (icon == Icons.wb_sunny) return 'wb_sunny';
    if (icon == Icons.public) return 'public';
    if (icon == Icons.psychology) return 'psychology';
    if (icon == Icons.flash_on) return 'flash_on';
    if (icon == Icons.hourglass_bottom) return 'hourglass_bottom';
    if (icon == Icons.palette) return 'palette';
    if (icon == Icons.electric_bolt) return 'electric_bolt';
    if (icon == Icons.account_balance) return 'account_balance';
    return 'movie_creation_outlined';
  }
}
