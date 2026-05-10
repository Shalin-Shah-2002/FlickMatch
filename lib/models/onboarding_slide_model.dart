import 'package:flutter/material.dart';

class OnboardingSlideModel {
  const OnboardingSlideModel({
    required this.title,
    required this.description,
    required this.background,
    required this.artworkType,
  });

  final String title;
  final String description;
  final List<Color> background;
  final OnboardingArtworkType artworkType;
}

enum OnboardingArtworkType { hero, swipeCard, watchlistCard }
