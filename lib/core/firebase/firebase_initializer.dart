import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../firebase_options.dart';
import '../logging/app_logger.dart';

final firebaseReadyProvider = Provider<bool>((ref) => false);

class FirebaseInitializer {
  const FirebaseInitializer._();

  static Future<bool> initialize() async {
    return AppLogger.runAsync<bool>(
      function: 'FirebaseInitializer.initialize',
      layer: 'firebase',
      action: () async {
        if (Firebase.apps.isNotEmpty) {
          AppLogger.info(
            'firebase_already_initialized',
            layer: 'firebase',
            data: {'appCount': Firebase.apps.length},
          );
          return true;
        }

        final options = _tryGetOptions();
        if (options == null) {
          AppLogger.warn(
            'firebase_options_missing',
            layer: 'firebase',
            data: const {'reason': 'unsupported_platform'},
          );
          return false;
        }

        try {
          await Firebase.initializeApp(options: options);
          AppLogger.info(
            'firebase_initialized',
            layer: 'firebase',
            data: const {'status': 'ok'},
          );
          return true;
        } on Object catch (error, stackTrace) {
          AppLogger.error(
            'firebase_initialize_failed',
            layer: 'firebase',
            error: error,
            stackTrace: stackTrace,
          );
          return false;
        }
      },
    );
  }

  static FirebaseOptions? _tryGetOptions() {
    try {
      return DefaultFirebaseOptions.currentPlatform;
    } on UnsupportedError {
      return null;
    }
  }
}
