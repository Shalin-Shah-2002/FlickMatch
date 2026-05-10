import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/logging/app_logger.dart';

enum AppStage { swipe, loading, results, watchlist, profile }

class AppFlowController extends StateNotifier<AppStage> {
  AppFlowController() : super(AppStage.swipe);

  void showSwipe() {
    _setStage(AppStage.swipe, 'AppFlowController.showSwipe');
  }

  void showLoading() {
    _setStage(AppStage.loading, 'AppFlowController.showLoading');
  }

  void showResults() {
    _setStage(AppStage.results, 'AppFlowController.showResults');
  }

  void showWatchlist() {
    _setStage(AppStage.watchlist, 'AppFlowController.showWatchlist');
  }

  void showProfile() {
    _setStage(AppStage.profile, 'AppFlowController.showProfile');
  }

  void _setStage(AppStage nextStage, String function) {
    AppLogger.runSync<void>(
      function: function,
      layer: 'app_flow',
      request: {'from': state.name, 'to': nextStage.name},
      action: () => state = nextStage,
      responseMapper: (_) => {'stage': state.name},
    );
  }
}

final appFlowProvider = StateNotifierProvider<AppFlowController, AppStage>(
  (ref) => AppFlowController(),
);
