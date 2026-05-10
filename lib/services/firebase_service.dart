import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/firebase/firebase_initializer.dart';
import '../core/logging/app_logger.dart';

final firebaseServiceProvider = Provider<FirebaseService>(
  (ref) => FirebaseService(ref.watch(firebaseReadyProvider)),
);

class FirebaseService {
  const FirebaseService(this.isReady);

  final bool isReady;

  FirebaseAuth? get auth {
    return AppLogger.runSync<FirebaseAuth?>(
      function: 'FirebaseService.auth',
      layer: 'firebase',
      request: {'isReady': isReady, 'appCount': Firebase.apps.length},
      action: () {
        if (!isReady || Firebase.apps.isEmpty) {
          AppLogger.warn(
            'firebase_auth_unavailable',
            layer: 'firebase',
            data: {'isReady': isReady, 'appCount': Firebase.apps.length},
          );
          return null;
        }
        return FirebaseAuth.instance;
      },
      responseMapper: (auth) => {'available': auth != null},
    );
  }

  FirebaseFirestore? get firestore {
    return AppLogger.runSync<FirebaseFirestore?>(
      function: 'FirebaseService.firestore',
      layer: 'firebase',
      request: {'isReady': isReady, 'appCount': Firebase.apps.length},
      action: () {
        if (!isReady || Firebase.apps.isEmpty) {
          AppLogger.warn(
            'firebase_firestore_unavailable',
            layer: 'firebase',
            data: {'isReady': isReady, 'appCount': Firebase.apps.length},
          );
          return null;
        }
        return FirebaseFirestore.instance;
      },
      responseMapper: (firestore) => {'available': firestore != null},
    );
  }

  CollectionReference<Map<String, dynamic>>? collection(String path) {
    return AppLogger.runSync<CollectionReference<Map<String, dynamic>>?>(
      function: 'FirebaseService.collection',
      layer: 'firebase',
      request: {'path': path},
      action: () => firestore?.collection(path),
      responseMapper: (reference) => {
        'available': reference != null,
        'path': path,
      },
    );
  }
}
