import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/logging/app_logger.dart';
import '../models/models.dart';
import '../services/firebase_service.dart';
import '../services/flickmatch_repository.dart';

enum AuthScreenMode { login, register }

class AuthUiState {
  const AuthUiState({
    required this.mode,
    required this.isLoading,
    this.errorMessage,
  });

  const AuthUiState.initial()
    : mode = AuthScreenMode.login,
      isLoading = false,
      errorMessage = null;

  final AuthScreenMode mode;
  final bool isLoading;
  final String? errorMessage;

  AuthUiState copyWith({
    AuthScreenMode? mode,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AuthUiState(
      mode: mode ?? this.mode,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class AuthController extends StateNotifier<AuthUiState> {
  AuthController(this._firebaseService, this._repository)
    : super(const AuthUiState.initial());

  final FirebaseService _firebaseService;
  final FlickmatchRepository _repository;

  FirebaseAuth get _auth {
    return AppLogger.runSync<FirebaseAuth>(
      function: 'AuthController._auth',
      layer: 'auth',
      action: () {
        final auth = _firebaseService.auth;
        if (auth == null) {
          throw StateError(
            'Firebase Auth is not ready. Check Firebase configuration first.',
          );
        }
        return auth;
      },
      responseMapper: (_) => const {'status': 'ok'},
    );
  }

  void showLogin() {
    AppLogger.trace(
      'function_start',
      layer: 'auth',
      data: const {'function': 'AuthController.showLogin'},
    );
    state = state.copyWith(mode: AuthScreenMode.login, clearError: true);
  }

  void showRegister() {
    AppLogger.trace(
      'function_start',
      layer: 'auth',
      data: const {'function': 'AuthController.showRegister'},
    );
    state = state.copyWith(mode: AuthScreenMode.register, clearError: true);
  }

  void clearError() {
    AppLogger.trace(
      'function_start',
      layer: 'auth',
      data: const {'function': 'AuthController.clearError'},
    );
    state = state.copyWith(clearError: true);
  }

  Future<void> signInWithEmail(AuthLoginModel input) async {
    await AppLogger.runAsync<void>(
      function: 'AuthController.signInWithEmail',
      layer: 'auth',
      request: {'email': input.email.trim(), 'password': input.password},
      action: () async {
        if (state.isLoading) return;

        final email = input.email.trim();
        if (email.isEmpty || input.password.isEmpty) {
          state = state.copyWith(
            errorMessage: 'Please enter both email and password.',
          );
          return;
        }

        await _runAuthCall(() async {
          AppLogger.info(
            'auth_request',
            layer: 'auth',
            data: {'provider': 'email', 'operation': 'sign_in', 'email': email},
          );
          final credential = await _auth.signInWithEmailAndPassword(
            email: email,
            password: input.password,
          );
          AppLogger.info(
            'auth_response',
            layer: 'auth',
            data: {
              'provider': 'email',
              'operation': 'sign_in',
              'userId': credential.user?.uid,
            },
          );
          await _syncUserDocument(credential.user);
        });
      },
      responseMapper: (_) => {
        'status': state.errorMessage == null ? 'ok' : 'error',
      },
    );
  }

  Future<void> registerWithEmail(AuthRegistrationModel input) async {
    await AppLogger.runAsync<void>(
      function: 'AuthController.registerWithEmail',
      layer: 'auth',
      request: {
        'name': input.name.trim(),
        'email': input.email.trim(),
        'password': input.password,
      },
      action: () async {
        if (state.isLoading) return;

        final name = input.name.trim();
        final email = input.email.trim();
        if (name.isEmpty || email.isEmpty || input.password.isEmpty) {
          state = state.copyWith(errorMessage: 'Please fill all fields.');
          return;
        }
        if (input.password.length < 6) {
          state = state.copyWith(
            errorMessage: 'Password must be at least 6 characters.',
          );
          return;
        }

        await _runAuthCall(() async {
          AppLogger.info(
            'auth_request',
            layer: 'auth',
            data: {
              'provider': 'email',
              'operation': 'register',
              'email': email,
            },
          );
          final credential = await _auth.createUserWithEmailAndPassword(
            email: email,
            password: input.password,
          );

          final user = credential.user;
          if (user != null && name.isNotEmpty) {
            await user.updateDisplayName(name);
          }

          AppLogger.info(
            'auth_response',
            layer: 'auth',
            data: {
              'provider': 'email',
              'operation': 'register',
              'userId': user?.uid,
            },
          );
          await _syncUserDocument(user, preferredName: name);
        });
      },
      responseMapper: (_) => {
        'status': state.errorMessage == null ? 'ok' : 'error',
      },
    );
  }

  Future<void> continueAsGuest() async {
    await AppLogger.runAsync<void>(
      function: 'AuthController.continueAsGuest',
      layer: 'auth',
      action: () async {
        if (state.isLoading) return;

        await _runAuthCall(() async {
          AppLogger.info(
            'auth_request',
            layer: 'auth',
            data: const {'provider': 'anonymous', 'operation': 'sign_in'},
          );
          final credential = await _auth.signInAnonymously();
          AppLogger.info(
            'auth_response',
            layer: 'auth',
            data: {
              'provider': 'anonymous',
              'operation': 'sign_in',
              'userId': credential.user?.uid,
            },
          );
          await _syncUserDocument(credential.user, preferredName: 'Guest');
        });
      },
      responseMapper: (_) => {
        'status': state.errorMessage == null ? 'ok' : 'error',
      },
    );
  }

  Future<void> signInWithGoogle() async {
    await AppLogger.runAsync<void>(
      function: 'AuthController.signInWithGoogle',
      layer: 'auth',
      action: () async {
        if (state.isLoading) return;

        await _runAuthCall(() async {
          final provider = GoogleAuthProvider()..addScope('email');
          AppLogger.info(
            'auth_request',
            layer: 'auth',
            data: {
              'provider': 'google',
              'operation': 'sign_in',
              'platform': kIsWeb ? 'web' : 'native',
            },
          );

          final credential = kIsWeb
              ? await _auth.signInWithPopup(provider)
              : await _auth.signInWithProvider(provider);
          AppLogger.info(
            'auth_response',
            layer: 'auth',
            data: {
              'provider': 'google',
              'operation': 'sign_in',
              'userId': credential.user?.uid,
            },
          );
          await _syncUserDocument(credential.user);
        });
      },
      responseMapper: (_) => {
        'status': state.errorMessage == null ? 'ok' : 'error',
      },
    );
  }

  Future<void> signOut() async {
    await AppLogger.runAsync<void>(
      function: 'AuthController.signOut',
      layer: 'auth',
      action: () async {
        AppLogger.info(
          'auth_request',
          layer: 'auth',
          data: const {'operation': 'sign_out'},
        );
        await _auth.signOut();
        AppLogger.info(
          'auth_response',
          layer: 'auth',
          data: const {'operation': 'sign_out', 'status': 'ok'},
        );
        showLogin();
      },
      responseMapper: (_) => const {'status': 'ok'},
    );
  }

  Future<void> _runAuthCall(Future<void> Function() task) async {
    await AppLogger.runAsync<void>(
      function: 'AuthController._runAuthCall',
      layer: 'auth',
      action: () async {
        state = state.copyWith(isLoading: true, clearError: true);

        try {
          await task();
          state = state.copyWith(
            isLoading: false,
            clearError: true,
            mode: AuthScreenMode.login,
          );
        } on FirebaseAuthException catch (e, stackTrace) {
          AppLogger.warn(
            'auth_exception',
            layer: 'auth',
            data: {'code': e.code, 'message': e.message},
          );
          AppLogger.error(
            'auth_exception_stack',
            layer: 'auth',
            error: e,
            stackTrace: stackTrace,
          );
          state = state.copyWith(
            isLoading: false,
            errorMessage: _messageFromAuthError(e),
          );
        } on StateError catch (e, stackTrace) {
          AppLogger.error(
            'auth_state_error',
            layer: 'auth',
            error: e,
            stackTrace: stackTrace,
          );
          state = state.copyWith(isLoading: false, errorMessage: e.message);
        } on Object catch (error, stackTrace) {
          AppLogger.error(
            'auth_unknown_error',
            layer: 'auth',
            error: error,
            stackTrace: stackTrace,
          );
          state = state.copyWith(
            isLoading: false,
            errorMessage: 'Something went wrong. Please try again.',
          );
        }
      },
      responseMapper: (_) => {
        'isLoading': state.isLoading,
        'hasError': state.errorMessage != null,
      },
    );
  }

  Future<void> _syncUserDocument(User? user, {String? preferredName}) async {
    await AppLogger.runAsync<void>(
      function: 'AuthController._syncUserDocument',
      layer: 'auth',
      request: {'userId': user?.uid, 'preferredName': preferredName},
      action: () async {
        if (user == null) return;

        final now = DateTime.now();
        final existing = await _repository.getUserById(user.uid);
        final normalizedPreferredName = preferredName?.trim();
        final nameCandidate =
            (normalizedPreferredName != null &&
                normalizedPreferredName.isNotEmpty)
            ? normalizedPreferredName
            : user.displayName;

        final mergedUser = UserModel(
          id: user.uid,
          name: nameCandidate ?? existing?.name,
          email: user.email ?? existing?.email,
          authId: user.uid,
          createdAt: existing?.createdAt ?? now,
          updatedAt: now,
          onboardingCompleted: existing?.onboardingCompleted ?? false,
        );

        AppLogger.info(
          'user_sync_request',
          layer: 'auth',
          data: {'userId': mergedUser.id, 'req': mergedUser.toMap()},
        );
        await _repository.upsertUser(mergedUser);
        AppLogger.info(
          'user_sync_response',
          layer: 'auth',
          data: {'userId': mergedUser.id, 'status': 'ok'},
        );
      },
      responseMapper: (_) => {'status': user == null ? 'skipped' : 'ok'},
    );
  }

  String _messageFromAuthError(FirebaseAuthException error) {
    return AppLogger.runSync<String>(
      function: 'AuthController._messageFromAuthError',
      layer: 'auth',
      request: {'code': error.code},
      action: () {
        switch (error.code) {
          case 'invalid-email':
            return 'Please enter a valid email address.';
          case 'user-disabled':
            return 'This account is disabled.';
          case 'user-not-found':
          case 'wrong-password':
          case 'invalid-credential':
            return 'Invalid email or password.';
          case 'email-already-in-use':
            return 'This email is already registered.';
          case 'weak-password':
            return 'Password is too weak. Use at least 6 characters.';
          case 'operation-not-allowed':
            return 'Enable this sign-in method in Firebase Authentication.';
          case 'invalid-cert-hash':
            return 'Google sign-in is not configured for this Android build. '
                'Add this machine\'s SHA-1 and SHA-256 certificate '
                'fingerprints to the Firebase Android app, then download the '
                'updated google-services.json.';
          case 'network-request-failed':
            return 'Network issue. Check your connection and retry.';
          case 'popup-closed-by-user':
            return 'Google sign-in was cancelled.';
          case 'web-context-cancelled':
            return 'Google sign-in was interrupted. Try again.';
          case 'internal-error':
            return 'Google sign-in is not fully configured for iOS. '
                'Enable Google provider in Firebase Auth, then download and '
                'replace ios/Runner/GoogleService-Info.plist so it contains '
                'CLIENT_ID and REVERSED_CLIENT_ID.';
          default:
            return error.message ?? 'Authentication failed. Please try again.';
        }
      },
      responseMapper: (message) => {'message': message},
    );
  }
}

final firebaseAuthStateProvider = StreamProvider<User?>((ref) {
  final auth = ref.watch(firebaseServiceProvider).auth;
  if (auth == null) {
    AppLogger.warn(
      'firebase_auth_state_stream_unavailable',
      layer: 'auth',
      data: const {'reason': 'auth_not_ready'},
    );
    return Stream<User?>.value(null);
  }
  return auth.authStateChanges().map((user) {
    AppLogger.info(
      'firebase_auth_state_changed',
      layer: 'auth',
      data: {'userId': user?.uid, 'isAuthenticated': user != null},
    );
    return user;
  });
});

final authProvider = StateNotifierProvider<AuthController, AuthUiState>(
  (ref) => AuthController(
    ref.watch(firebaseServiceProvider),
    ref.watch(flickmatchRepositoryProvider),
  ),
);
