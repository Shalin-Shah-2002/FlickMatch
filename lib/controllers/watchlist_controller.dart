import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/logging/app_logger.dart';
import '../models/recommendation_item.dart';

class WatchlistController extends StateNotifier<List<RecommendationItem>> {
  WatchlistController() : super(const []) {
    _load();
  }

  static const _storageKey = 'flickmatch_watchlist';

  Future<void> _load() async {
    await AppLogger.runAsync<void>(
      function: 'WatchlistController._load',
      layer: 'watchlist',
      request: {'storageKey': _storageKey},
      action: () async {
        final started = DateTime.now();
        AppLogger.dbRequest(operation: 'get', path: _storageKey);
        try {
          final prefs = await SharedPreferences.getInstance();
          final raw = prefs.getStringList(_storageKey) ?? const [];
          state = raw.map(RecommendationItem.fromJson).toList();
          AppLogger.dbResponse(
            operation: 'get',
            path: _storageKey,
            response: {'count': state.length},
            durationMs: DateTime.now().difference(started).inMilliseconds,
          );
        } catch (error, stackTrace) {
          AppLogger.dbError(
            operation: 'get',
            path: _storageKey,
            error: error,
            stackTrace: stackTrace,
            durationMs: DateTime.now().difference(started).inMilliseconds,
          );
          rethrow;
        }
      },
      responseMapper: (_) => {'count': state.length},
    );
  }

  Future<void> _save() async {
    await AppLogger.runAsync<void>(
      function: 'WatchlistController._save',
      layer: 'watchlist',
      request: {
        'storageKey': _storageKey,
        'req': {'count': state.length},
      },
      action: () async {
        final started = DateTime.now();
        final payload = state
            .map((item) => item.toJson())
            .toList(growable: false);
        AppLogger.dbRequest(
          operation: 'set',
          path: _storageKey,
          request: {'count': payload.length, 'req': payload},
        );

        try {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setStringList(_storageKey, payload);
          AppLogger.dbResponse(
            operation: 'set',
            path: _storageKey,
            response: {'count': payload.length},
            durationMs: DateTime.now().difference(started).inMilliseconds,
          );
        } catch (error, stackTrace) {
          AppLogger.dbError(
            operation: 'set',
            path: _storageKey,
            error: error,
            stackTrace: stackTrace,
            durationMs: DateTime.now().difference(started).inMilliseconds,
          );
          rethrow;
        }
      },
      responseMapper: (_) => {'count': state.length},
    );
  }

  bool isSaved(String id) {
    return AppLogger.runSync<bool>(
      function: 'WatchlistController.isSaved',
      layer: 'watchlist',
      request: {'id': id},
      action: () => state.any((item) => item.id == id),
      responseMapper: (isSaved) => {'isSaved': isSaved},
    );
  }

  Future<void> toggle(RecommendationItem item) async {
    await AppLogger.runAsync<void>(
      function: 'WatchlistController.toggle',
      layer: 'watchlist',
      request: {'itemId': item.id, 'itemTitle': item.title},
      action: () async {
        if (isSaved(item.id)) {
          state = state.where((it) => it.id != item.id).toList();
        } else {
          state = [...state, item];
        }
        await _save();
      },
      responseMapper: (_) => {'count': state.length},
    );
  }

  Future<void> remove(String id) async {
    await AppLogger.runAsync<void>(
      function: 'WatchlistController.remove',
      layer: 'watchlist',
      request: {'id': id},
      action: () async {
        state = state.where((item) => item.id != id).toList();
        await _save();
      },
      responseMapper: (_) => {'count': state.length},
    );
  }

  Future<void> clear() async {
    await AppLogger.runAsync<void>(
      function: 'WatchlistController.clear',
      layer: 'watchlist',
      action: () async {
        state = const [];
        await _save();
      },
      responseMapper: (_) => {'count': state.length},
    );
  }
}

final watchlistProvider =
    StateNotifierProvider<WatchlistController, List<RecommendationItem>>(
      (ref) => WatchlistController(),
    );
