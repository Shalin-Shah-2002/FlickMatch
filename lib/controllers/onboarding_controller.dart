import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/logging/app_logger.dart';
import '../models/preference_card_model.dart';

class OnboardingState {
  const OnboardingState({
    required this.cards,
    required this.currentIndex,
    required this.likedCards,
    required this.skippedCards,
  });

  final List<PreferenceCardModel> cards;
  final int currentIndex;
  final List<PreferenceCardModel> likedCards;
  final List<PreferenceCardModel> skippedCards;

  bool get isComplete => currentIndex >= cards.length;

  PreferenceCardModel? get currentCard =>
      isComplete ? null : cards[currentIndex];

  OnboardingState copyWith({
    List<PreferenceCardModel>? cards,
    int? currentIndex,
    List<PreferenceCardModel>? likedCards,
    List<PreferenceCardModel>? skippedCards,
  }) {
    return OnboardingState(
      cards: cards ?? this.cards,
      currentIndex: currentIndex ?? this.currentIndex,
      likedCards: likedCards ?? this.likedCards,
      skippedCards: skippedCards ?? this.skippedCards,
    );
  }
}

class OnboardingController extends StateNotifier<OnboardingState> {
  OnboardingController()
    : super(
        OnboardingState(
          cards: _defaultCards,
          currentIndex: 0,
          likedCards: const [],
          skippedCards: const [],
        ),
      );

  static const List<PreferenceCardModel> _defaultCards = [
    PreferenceCardModel(
      id: 'g_action_scifi',
      label: 'Action & Sci-Fi',
      description: 'High energy stories with bold worlds and stakes.',
      icon: Icons.rocket_launch,
      category: 'Genre',
    ),
    PreferenceCardModel(
      id: 'g_romance_slice',
      label: 'Romance & Slice of Life',
      description: 'Character-driven stories and emotional moments.',
      icon: Icons.favorite,
      category: 'Genre',
    ),
    PreferenceCardModel(
      id: 'g_cyberpunk_anime',
      label: 'Cyberpunk Anime',
      description: 'Neon-lit futures blending advanced tech with deep emotion.',
      icon: Icons.memory,
      category: 'Genre Vibe',
    ),
    PreferenceCardModel(
      id: 'g_animation_anime',
      label: 'Animation & Anime',
      description: 'Expressive worlds, stylized motion, and big feelings.',
      icon: Icons.animation,
      category: 'Genre',
    ),
    PreferenceCardModel(
      id: 'g_comedy',
      label: 'Smart Comedy',
      description: 'Clever timing, oddball characters, and lighter energy.',
      icon: Icons.theater_comedy,
      category: 'Genre',
    ),
    PreferenceCardModel(
      id: 'g_thriller',
      label: 'Mystery Thrillers',
      description: 'Tension, secrets, reversals, and late-night momentum.',
      icon: Icons.search,
      category: 'Genre',
    ),
    PreferenceCardModel(
      id: 'g_horror',
      label: 'Horror Nights',
      description: 'Dread, supernatural edges, and a sharp pulse.',
      icon: Icons.nights_stay,
      category: 'Genre',
    ),
    PreferenceCardModel(
      id: 'g_fantasy',
      label: 'Fantasy Quests',
      description: 'Magic, mythic stakes, and transportive adventure.',
      icon: Icons.auto_awesome,
      category: 'Genre',
    ),
    PreferenceCardModel(
      id: 'g_crime',
      label: 'Crime & Tension',
      description: 'Morally messy plots with pressure on every decision.',
      icon: Icons.policy,
      category: 'Genre',
    ),
    PreferenceCardModel(
      id: 'g_family',
      label: 'Family Friendly',
      description: 'Warm stories with wonder, humor, and big-hearted arcs.',
      icon: Icons.family_restroom,
      category: 'Genre',
    ),
    PreferenceCardModel(
      id: 'm_deep_emotional',
      label: 'Deep & Emotional',
      description: 'Thoughtful narratives with meaningful arcs.',
      icon: Icons.psychology_alt,
      category: 'Mood',
    ),
    PreferenceCardModel(
      id: 'm_light_cozy',
      label: 'Light & Cozy',
      description: 'Comfort-watch energy with easy charm and low stress.',
      icon: Icons.wb_sunny,
      category: 'Mood',
    ),
    PreferenceCardModel(
      id: 'm_dark_gritty',
      label: 'Dark & Gritty',
      description: 'Grounded pressure, harsh choices, and shadowy tone.',
      icon: Icons.dark_mode,
      category: 'Mood',
    ),
    PreferenceCardModel(
      id: 'm_epic_worlds',
      label: 'Epic Worlds',
      description: 'Large-scale stories with spectacle and mythology.',
      icon: Icons.public,
      category: 'Mood',
    ),
    PreferenceCardModel(
      id: 'm_mind_bending',
      label: 'Mind-Bending',
      description: 'Reality shifts, puzzles, timelines, and strange ideas.',
      icon: Icons.psychology,
      category: 'Mood',
    ),
    PreferenceCardModel(
      id: 'm_high_energy',
      label: 'High Energy',
      description: 'Fast pacing, kinetic scenes, and constant forward motion.',
      icon: Icons.flash_on,
      category: 'Pace',
    ),
    PreferenceCardModel(
      id: 'm_slow_burn',
      label: 'Slow Burn',
      description: 'Patient tension that rewards attention and atmosphere.',
      icon: Icons.hourglass_bottom,
      category: 'Pace',
    ),
    PreferenceCardModel(
      id: 'm_visual_feast',
      label: 'Visual Feast',
      description: 'Striking cinematography, color, and memorable frames.',
      icon: Icons.palette,
      category: 'Visual Vibe',
    ),
    PreferenceCardModel(
      id: 'v_neon',
      label: 'Neon Futures',
      description: 'Electric city nights, tech worlds, and glossy atmosphere.',
      icon: Icons.electric_bolt,
      category: 'Visual Vibe',
    ),
    PreferenceCardModel(
      id: 'v_period',
      label: 'Period Drama',
      description: 'Historical texture, grand costumes, and elegant tension.',
      icon: Icons.account_balance,
      category: 'Visual Vibe',
    ),
    PreferenceCardModel(
      id: 'known_interstellar_naruto',
      label: 'Loved Interstellar / Naruto',
      description: 'Known titles to help infer your baseline taste.',
      icon: Icons.local_movies,
      category: 'Known Title',
    ),
  ];

  void likeCurrentCard() {
    AppLogger.runSync<void>(
      function: 'OnboardingController.likeCurrentCard',
      layer: 'onboarding',
      action: () => _advance(true),
      responseMapper: (_) => {'currentIndex': state.currentIndex},
    );
  }

  void skipCurrentCard() {
    AppLogger.runSync<void>(
      function: 'OnboardingController.skipCurrentCard',
      layer: 'onboarding',
      action: () => _advance(false),
      responseMapper: (_) => {'currentIndex': state.currentIndex},
    );
  }

  void _advance(bool liked) {
    AppLogger.runSync<void>(
      function: 'OnboardingController._advance',
      layer: 'onboarding',
      request: {'liked': liked, 'currentIndex': state.currentIndex},
      action: () {
        if (state.isComplete) {
          return;
        }

        final card = state.currentCard;
        if (card == null) {
          return;
        }

        final likedCards = [...state.likedCards];
        final skippedCards = [...state.skippedCards];

        if (liked) {
          likedCards.add(card);
        } else {
          skippedCards.add(card);
        }

        state = state.copyWith(
          currentIndex: state.currentIndex + 1,
          likedCards: likedCards,
          skippedCards: skippedCards,
        );
      },
      responseMapper: (_) => {
        'currentIndex': state.currentIndex,
        'likedCount': state.likedCards.length,
        'skippedCount': state.skippedCards.length,
      },
    );
  }

  void restart() {
    AppLogger.runSync<void>(
      function: 'OnboardingController.restart',
      layer: 'onboarding',
      action: () {
        state = state.copyWith(
          currentIndex: 0,
          likedCards: const [],
          skippedCards: const [],
        );
      },
      responseMapper: (_) => const {'status': 'reset'},
    );
  }
}

final onboardingProvider =
    StateNotifierProvider<OnboardingController, OnboardingState>(
      (ref) => OnboardingController(),
    );
