import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../controllers/auth_controller.dart';
import '../../models/auth_login_model.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key, required this.onShowRegister});

  final VoidCallback onShowRegister;

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final authController = ref.read(authProvider.notifier);
    final width = MediaQuery.sizeOf(context).width;
    final contentWidth = width > 460 ? 420.0 : width;
    final availableHeight =
        MediaQuery.sizeOf(context).height -
        MediaQuery.viewPaddingOf(context).vertical;
    final compactLayout = availableHeight < 760;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF7F2F0), Color(0xFFF4EDEE)],
          ),
        ),
        child: Align(
          alignment: Alignment.topCenter,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: contentWidth,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  32,
                  compactLayout ? 24.0 : 64.0,
                  32,
                  compactLayout ? 20.0 : 40.0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // ── App name ──────────────────────────────────────────
                    const Text(
                      'FlickMatch',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 38,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF0E0D10),
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Find your next favorite match.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w400,
                        color: Color(0xFF6D6870),
                        height: 1.4,
                      ),
                    ),

                    SizedBox(height: compactLayout ? 16.0 : 52.0),

                    // ── Welcome Back ──────────────────────────────────────
                    const Text(
                      'Welcome Back',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1A1820),
                      ),
                    ),

                    SizedBox(height: compactLayout ? 18.0 : 42.0),

                    // ── EMAIL ─────────────────────────────────────────────
                    const _FieldLabel('EMAIL'),
                    const SizedBox(height: 10),
                    _AuthInput(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      hintText: 'hello@flickmatch.com',
                      prefixIcon: Icons.mail_outline_rounded,
                    ),

                    SizedBox(height: compactLayout ? 12.0 : 22.0),

                    // ── PASSWORD ──────────────────────────────────────────
                    const _FieldLabel('PASSWORD'),
                    const SizedBox(height: 10),
                    _AuthInput(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      textInputAction: TextInputAction.done,
                      hintText: '••••••••',
                      prefixIcon: Icons.lock_outline_rounded,
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          size: 20,
                          color: const Color(0xFF8A8690),
                        ),
                        onPressed: () => setState(
                          () => _obscurePassword = !_obscurePassword,
                        ),
                      ),
                      onSubmitted: (_) => _submit(authController),
                    ),

                    // ── Error message ─────────────────────────────────────
                    if (authState.errorMessage != null) ...[
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFEBEE),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          authState.errorMessage!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 13.5,
                            color: Color(0xFFB00020),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],

                    SizedBox(height: compactLayout ? 16.0 : 36.0),

                    // ── Login button ──────────────────────────────────────
                    SizedBox(
                      height: compactLayout ? 56.0 : 60.0,
                      child: ElevatedButton(
                        onPressed: authState.isLoading
                            ? null
                            : () => _submit(authController),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0E0D10),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(999),
                          ),
                          disabledBackgroundColor: const Color(0xFF3A3840),
                        ),
                        child: authState.isLoading
                            ? const SizedBox(
                                height: 22,
                                width: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.4,
                                  color: Colors.white,
                                ),
                              )
                            : const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'Login',
                                    style: TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 0.2,
                                    ),
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    '→',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),

                    SizedBox(height: compactLayout ? 12.0 : 26.0),

                    // ── OR divider ────────────────────────────────────────
                    const Row(
                      children: [
                        Expanded(
                          child: Divider(
                            color: Color(0xFFD6D0D8),
                            thickness: 1,
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 14),
                          child: Text(
                            'OR',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 1.2,
                              color: Color(0xFF8A8690),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Divider(
                            color: Color(0xFFD6D0D8),
                            thickness: 1,
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: compactLayout ? 12.0 : 26.0),

                    // ── Continue with Google ─────────────────────────────
                    SizedBox(
                      height: compactLayout ? 56.0 : 60.0,
                      child: OutlinedButton(
                        onPressed: authState.isLoading
                            ? null
                            : authController.signInWithGoogle,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF0E0D10),
                          backgroundColor: const Color(0xFFFCFAFB),
                          side: const BorderSide(
                            color: Color(0xFF0E0D10),
                            width: 1.5,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                        child: const FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text('🎬', style: TextStyle(fontSize: 20)),
                              SizedBox(width: 10),
                              Text(
                                'Continue with Google',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF0E0D10),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: compactLayout ? 20.0 : 56.0),

                    // ── Sign Up ───────────────────────────────────────────
                    Center(
                      child: TextButton(
                        onPressed: authState.isLoading
                            ? null
                            : widget.onShowRegister,
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text(
                          'Sign Up',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            decoration: TextDecoration.underline,
                            decorationColor: Color(0xFF49464D),
                            decorationThickness: 1.5,
                            color: Color(0xFF49464D),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // ── Continue as Guest ────────────────────────────────
                    Center(
                      child: TextButton(
                        onPressed: authState.isLoading
                            ? null
                            : authController.continueAsGuest,
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text(
                          'Continue as Guest',
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w400,
                            color: Color(0xFF8A8690),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _submit(AuthController authController) async {
    await authController.signInWithEmail(
      AuthLoginModel(
        email: _emailController.text,
        password: _passwordController.text,
      ),
    );
  }
}

// ────────────────────────────────────────────────────────────────────────────
// Private widgets
// ────────────────────────────────────────────────────────────────────────────

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 11.5,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.4,
        color: Color(0xFF4F4A52),
      ),
    );
  }
}

class _AuthInput extends StatelessWidget {
  const _AuthInput({
    required this.controller,
    required this.hintText,
    required this.prefixIcon,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.onSubmitted,
    this.suffixIcon,
  });

  final TextEditingController controller;
  final String hintText;
  final IconData prefixIcon;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;
  final Widget? suffixIcon;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      onSubmitted: onSubmitted,
      style: const TextStyle(
        fontSize: 15.5,
        color: Color(0xFF1A1820),
        fontWeight: FontWeight.w500,
      ),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: const TextStyle(
          color: Color(0xFF9C99A2),
          fontSize: 15.5,
          fontWeight: FontWeight.w400,
        ),
        // Dark rounded square icon box – exact match to mockup
        prefixIconConstraints: const BoxConstraints(minWidth: 62),
        prefixIcon: Padding(
          padding: const EdgeInsets.only(left: 12, right: 6),
          child: Container(
            height: 34,
            width: 34,
            decoration: BoxDecoration(
              color: const Color(0xFF7E7B85),
              borderRadius: BorderRadius.circular(8),
            ),
            alignment: Alignment.center,
            child: Icon(prefixIcon, color: Colors.white, size: 18),
          ),
        ),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: const Color(0xFFDFDAE2),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(999),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(999),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(999),
          borderSide: const BorderSide(color: Color(0xFFB0AABC), width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 18,
        ),
      ),
    );
  }
}
