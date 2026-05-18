import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:p021/providers/auth_provider.dart';
import 'package:p021/routes/app_routes.dart';
import 'package:p021/shared/backgrounds/eco_background.dart';
import 'package:p021/shared/widgets/branding_header.dart';
import 'package:p021/shared/widgets/glass_card.dart';
import 'package:p021/theme/colors.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2), _navigate);
  }

  void _navigate() {
    if (!mounted) return;
    final user = ref.read(authStateProvider).valueOrNull;
    context.go(user != null ? AppRoutes.home : AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    return EcoBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
              GlassCard(
                glow: true,
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
                animated: false,
                child: const BrandingHeader()
                    .animate(onPlay: (c) => c.repeat())
                    .shimmer(
                      duration: 2200.ms,
                      color: AppColors.sageGlow.withValues(alpha: 0.45),
                    ),
              ).animate().fadeIn(duration: 800.ms).scale(begin: const Offset(0.9, 0.9)),
                  const SizedBox(height: 48),
                  const CircularProgressIndicator(color: AppColors.sage),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
