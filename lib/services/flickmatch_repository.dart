import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/logging/app_logger.dart';
import '../models/models.dart';
import 'firebase_service.dart';

final flickmatchRepositoryProvider = Provider<FlickmatchRepository>(
  (ref) => FlickmatchRepository(ref.watch(firebaseServiceProvider)),
);

class FlickmatchRepository {
  const FlickmatchRepository(this._firebase);

  final FirebaseService _firebase;

  bool get isReady => _firebase.isReady;

  Future<UserModel?> getUserById(String id) async {
    return AppLogger.runAsync<UserModel?>(
      function: 'FlickmatchRepository.getUserById',
      layer: 'repository',
      request: {'id': id},
      action: () async {
        final firestore = _requireFirestore();
        final path = 'users/$id';
        final started = DateTime.now();

        AppLogger.dbRequest(operation: 'get', path: path);
        try {
          final snapshot = await firestore.collection('users').doc(id).get();
          final data = snapshot.data();
          AppLogger.dbResponse(
            operation: 'get',
            path: path,
            response: {
              'exists': snapshot.exists,
              'keys': data?.keys.toList(growable: false) ?? const <String>[],
            },
            durationMs: DateTime.now().difference(started).inMilliseconds,
          );

          if (data == null) {
            return null;
          }
          return UserModel.fromMap({...data, 'id': id});
        } catch (error, stackTrace) {
          AppLogger.dbError(
            operation: 'get',
            path: path,
            error: error,
            stackTrace: stackTrace,
            durationMs: DateTime.now().difference(started).inMilliseconds,
          );
          rethrow;
        }
      },
      responseMapper: (user) => {'found': user != null, 'id': user?.id},
    );
  }

  Future<void> upsertUser(UserModel user) {
    final payload = user.toMap();
    return AppLogger.runAsync<void>(
      function: 'FlickmatchRepository.upsertUser',
      layer: 'repository',
      request: {'userId': user.id, 'req': payload},
      action: () => _set('users', user.id, payload),
      responseMapper: (_) => {'status': 'ok', 'userId': user.id},
    );
  }

  Future<void> saveUserPreference(UserPreferenceModel preference) {
    final payload = preference.toMap();
    return AppLogger.runAsync<void>(
      function: 'FlickmatchRepository.saveUserPreference',
      layer: 'repository',
      request: {'preferenceId': preference.id, 'req': payload},
      action: () => _set('userPreferences', preference.id, payload),
      responseMapper: (_) => {'status': 'ok', 'preferenceId': preference.id},
    );
  }

  Future<void> saveTasteProfile(TasteProfileModel profile) {
    final payload = profile.toMap();
    return AppLogger.runAsync<void>(
      function: 'FlickmatchRepository.saveTasteProfile',
      layer: 'repository',
      request: {'profileId': profile.id, 'req': payload},
      action: () => _set('tasteProfiles', profile.id, payload),
      responseMapper: (_) => {'status': 'ok', 'profileId': profile.id},
    );
  }

  Future<void> saveRecommendationSession(RecommendationSessionModel session) {
    final payload = session.toMap();
    return AppLogger.runAsync<void>(
      function: 'FlickmatchRepository.saveRecommendationSession',
      layer: 'repository',
      request: {'sessionId': session.id, 'req': payload},
      action: () => _set('recommendationSessions', session.id, payload),
      responseMapper: (_) => {'status': 'ok', 'sessionId': session.id},
    );
  }

  Future<void> saveRecommendationItems(List<RecommendationItem> items) async {
    await AppLogger.runAsync<void>(
      function: 'FlickmatchRepository.saveRecommendationItems',
      layer: 'repository',
      request: {
        'count': items.length,
        'itemIds': items.map((item) => item.id).toList(growable: false),
      },
      action: () async {
        final firestore = _requireFirestore();
        final batch = firestore.batch();
        final started = DateTime.now();
        const path = 'recommendationItems';

        AppLogger.dbRequest(
          operation: 'batch_set',
          path: path,
          request: {'count': items.length},
        );
        try {
          for (final item in items) {
            final ref = firestore.collection(path).doc(item.id);
            batch.set(ref, item.toMap(), SetOptions(merge: true));
          }

          await batch.commit();
          AppLogger.dbResponse(
            operation: 'batch_set',
            path: path,
            response: {'count': items.length},
            durationMs: DateTime.now().difference(started).inMilliseconds,
          );
        } catch (error, stackTrace) {
          AppLogger.dbError(
            operation: 'batch_set',
            path: path,
            error: error,
            stackTrace: stackTrace,
            durationMs: DateTime.now().difference(started).inMilliseconds,
          );
          rethrow;
        }
      },
      responseMapper: (_) => {'status': 'ok', 'count': items.length},
    );
  }

  Future<void> saveWatchlistItem(WatchlistItemModel item) {
    final payload = item.toMap();
    return AppLogger.runAsync<void>(
      function: 'FlickmatchRepository.saveWatchlistItem',
      layer: 'repository',
      request: {'itemId': item.id, 'req': payload},
      action: () => _set('watchlistItems', item.id, payload),
      responseMapper: (_) => {'status': 'ok', 'itemId': item.id},
    );
  }

  Future<void> removeWatchlistItem(String id) async {
    await AppLogger.runAsync<void>(
      function: 'FlickmatchRepository.removeWatchlistItem',
      layer: 'repository',
      request: {'id': id},
      action: () => _delete('watchlistItems', id),
      responseMapper: (_) => {'status': 'ok', 'id': id},
    );
  }

  Future<void> saveFeedback(FeedbackModel feedback) {
    final payload = feedback.toMap();
    return AppLogger.runAsync<void>(
      function: 'FlickmatchRepository.saveFeedback',
      layer: 'repository',
      request: {'feedbackId': feedback.id, 'req': payload},
      action: () => _set('feedback', feedback.id, payload),
      responseMapper: (_) => {'status': 'ok', 'feedbackId': feedback.id},
    );
  }

  Future<void> saveAppSettings(AppSettingsModel settings) {
    final payload = settings.toMap();
    return AppLogger.runAsync<void>(
      function: 'FlickmatchRepository.saveAppSettings',
      layer: 'repository',
      request: {'settingsId': settings.id, 'req': payload},
      action: () => _set('appSettings', settings.id, payload),
      responseMapper: (_) => {'status': 'ok', 'settingsId': settings.id},
    );
  }

  Future<void> _set(
    String collectionPath,
    String documentId,
    Map<String, dynamic> data,
  ) async {
    final path = '$collectionPath/$documentId';
    final started = DateTime.now();

    AppLogger.dbRequest(operation: 'set', path: path, request: data);
    try {
      await _requireFirestore()
          .collection(collectionPath)
          .doc(documentId)
          .set(data, SetOptions(merge: true));

      AppLogger.dbResponse(
        operation: 'set',
        path: path,
        response: {'merge': true, 'keys': data.keys.toList(growable: false)},
        durationMs: DateTime.now().difference(started).inMilliseconds,
      );
    } catch (error, stackTrace) {
      AppLogger.dbError(
        operation: 'set',
        path: path,
        error: error,
        stackTrace: stackTrace,
        durationMs: DateTime.now().difference(started).inMilliseconds,
      );
      rethrow;
    }
  }

  Future<void> _delete(String collectionPath, String documentId) async {
    final path = '$collectionPath/$documentId';
    final started = DateTime.now();

    AppLogger.dbRequest(operation: 'delete', path: path);
    try {
      await _requireFirestore()
          .collection(collectionPath)
          .doc(documentId)
          .delete();
      AppLogger.dbResponse(
        operation: 'delete',
        path: path,
        response: const {'status': 'deleted'},
        durationMs: DateTime.now().difference(started).inMilliseconds,
      );
    } catch (error, stackTrace) {
      AppLogger.dbError(
        operation: 'delete',
        path: path,
        error: error,
        stackTrace: stackTrace,
        durationMs: DateTime.now().difference(started).inMilliseconds,
      );
      rethrow;
    }
  }

  FirebaseFirestore _requireFirestore() {
    return AppLogger.runSync<FirebaseFirestore>(
      function: 'FlickmatchRepository._requireFirestore',
      layer: 'repository',
      action: () {
        final firestore = _firebase.firestore;
        if (firestore == null) {
          throw StateError(
            'Firebase is not ready. Configure Firebase before using Firestore.',
          );
        }
        return firestore;
      },
      responseMapper: (_) => const {'status': 'ok'},
    );
  }
}
