import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../controllers/auth_controller.dart';
import 'login_screen.dart';
import 'register_screen.dart';

class AuthScreen extends ConsumerWidget {
  const AuthScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final authController = ref.read(authProvider.notifier);

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 260),
      child: switch (authState.mode) {
        AuthScreenMode.login => LoginScreen(
          key: const ValueKey('login_screen'),
          onShowRegister: authController.showRegister,
        ),
        AuthScreenMode.register => RegisterScreen(
          key: const ValueKey('register_screen'),
          onShowLogin: authController.showLogin,
        ),
      },
    );
  }
}
