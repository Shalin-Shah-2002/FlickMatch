import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app.dart';
import 'core/firebase/firebase_initializer.dart';
import 'core/logging/app_logger.dart';

Future<void> main() async {
  await AppLogger.runAsync<void>(
    function: 'main',
    layer: 'bootstrap',
    action: () async {
      WidgetsFlutterBinding.ensureInitialized();
      AppLogger.info('app_bootstrap_started', layer: 'bootstrap');
      final firebaseReady = await FirebaseInitializer.initialize();

      runApp(
        ProviderScope(
          overrides: [firebaseReadyProvider.overrideWithValue(firebaseReady)],
          child: const FlickMatchApp(),
        ),
      );

      AppLogger.info(
        'app_bootstrap_completed',
        layer: 'bootstrap',
        data: {'firebaseReady': firebaseReady},
      );
    },
    responseMapper: (_) => const {'status': 'ok'},
  );
}
