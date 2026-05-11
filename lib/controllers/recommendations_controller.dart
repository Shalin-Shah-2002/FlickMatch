import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/logging/app_logger.dart';
import '../models/preference_card_model.dart';
import '../models/recommendation_item.dart';
import '../services/recommendation_service.dart';

enum RecommendationStatus { idle, loading, success, error }

class RecommendationsState {
  const RecommendationsState({
    required this.status,
    required this.items,
    this.errorMessage,
  });

  final RecommendationStatus status;
  final List<RecommendationItem> items;
  final String? errorMessage;

  RecommendationsState copyWith({
    RecommendationStatus? status,
    List<RecommendationItem>? items,
    String? errorMessage,
  }) {
    return RecommendationsState(
      status: status ?? this.status,
      items: items ?? this.items,
      errorMessage: errorMessage,
    );
  }
}

class RecommendationsController extends StateNotifier<RecommendationsState> {
  RecommendationsController(this._service)
    : super(
        const RecommendationsState(
          status: RecommendationStatus.idle,
          items: [],
        ),
      );

  final RecommendationService _service;

  Future<void> generate(
    List<PreferenceCardModel> likedCards, {
    List<PreferenceCardModel> skippedCards = const [],
  }) async {
    await AppLogger.runAsync<void>(
      function: 'RecommendationsController.generate',
      layer: 'recommendation',
      request: {
        'likedCount': likedCards.length,
        'skippedCount': skippedCards.length,
        'likedLabels': likedCards
            .map((card) => card.label)
            .toList(growable: false),
      },
      action: () async {
        state = state.copyWith(
          status: RecommendationStatus.loading,
          errorMessage: null,
        );

        try {
          final items = await _service.generateRecommendations(
            likedCards: likedCards,
            skippedCards: skippedCards,
          );
          state = state.copyWith(
            status: RecommendationStatus.success,
            items: items,
            errorMessage: null,
          );
        } catch (error, stackTrace) {
          AppLogger.error(
            'recommendation_generation_failed',
            layer: 'recommendation',
            error: error,
            stackTrace: stackTrace,
          );
          final errorMessage = error is StateError
              ? error.message.toString()
              : 'Could not generate recommendations. Please retry.';
          state = state.copyWith(
            status: RecommendationStatus.error,
            errorMessage: errorMessage,
          );
        }
      },
      responseMapper: (_) => {
        'status': state.status.name,
        'resultCount': state.items.length,
        'hasError': state.errorMessage != null,
      },
    );
  }

  void reset() {
    AppLogger.runSync<void>(
      function: 'RecommendationsController.reset',
      layer: 'recommendation',
      action: () {
        state = const RecommendationsState(
          status: RecommendationStatus.idle,
          items: [],
        );
      },
      responseMapper: (_) => const {'status': 'idle'},
    );
  }
}

final recommendationServiceProvider = Provider<RecommendationService>(
  (ref) => RecommendationService(),
);

final recommendationsProvider =
    StateNotifierProvider<RecommendationsController, RecommendationsState>(
      (ref) =>
          RecommendationsController(ref.read(recommendationServiceProvider)),
    );
