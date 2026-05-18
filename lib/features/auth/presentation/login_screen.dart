import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:p021/providers/auth_provider.dart';
import 'package:p021/shared/backgrounds/eco_background.dart';
import 'package:p021/shared/widgets/branding_header.dart';
import 'package:p021/shared/widgets/glass_card.dart';
import 'package:p021/shared/widgets/glass_text_field.dart';
import 'package:p021/theme/typography.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    await ref.read(authControllerProvider.notifier).signIn(
          _emailController.text.trim(),
          _passwordController.text,
        );
    final state = ref.read(authControllerProvider);
    if (state.hasError && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.error.toString())),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final loading = authState.isLoading;

    return EcoBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    const BrandingHeader()
                        .animate()
                        .fadeIn()
                        .scale(begin: const Offset(0.92, 0.92)),
                    const SizedBox(height: 24),
                    Text(
                      'Admin sign in',
                      style: AppTypography.sectionTitle(context),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Manage attendance, users, and sessions',
                      style: AppTypography.bodyMedium(context),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 28),
                    GlassCard(
                      child: Column(
                        children: [
                          GlassTextField(
                            controller: _emailController,
                            label: 'Email',
                            keyboardType: TextInputType.emailAddress,
                            prefixIcon: Icons.email_outlined,
                            validator: (v) {
                              if (v == null || v.isEmpty) return 'Enter email';
                              if (!v.contains('@')) return 'Invalid email';
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          GlassTextField(
                            controller: _passwordController,
                            label: 'Password',
                            obscureText: true,
                            prefixIcon: Icons.lock_outline,
                            validator: (v) =>
                                v == null || v.isEmpty ? 'Enter password' : null,
                          ),
                          const SizedBox(height: 24),
                          GradientGlassButton(
                            label: 'Sign In',
                            icon: Icons.login,
                            loading: loading,
                            onPressed: _login,
                          ),
                        ],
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
}
