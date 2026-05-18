import 'dart:math';

import 'package:flutter/material.dart';
import 'package:p021/theme/colors.dart';

class EcoBackground extends StatefulWidget {
  const EcoBackground({super.key, required this.child});
  final Widget child;

  @override
  State<EcoBackground> createState() => _EcoBackgroundState();
}

class _EcoBackgroundState extends State<EcoBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 24),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(decoration: BoxDecoration(gradient: AppColors.ecoGradient)),
        AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            return CustomPaint(
              painter: _EcoParticlePainter(progress: _controller.value),
            );
          },
        ),
        Positioned(
          top: -100,
          right: -80,
          child: Container(
            width: 280,
            height: 280,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppColors.sage.withValues(alpha: 0.18),
                  AppColors.sage.withValues(alpha: 0.0),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          bottom: -120,
          left: -100,
          child: Container(
            width: 320,
            height: 320,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppColors.sageDark.withValues(alpha: 0.2),
                  AppColors.sageDark.withValues(alpha: 0.0),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          top: MediaQuery.sizeOf(context).height * 0.35,
          left: -40,
          child: Container(
            width: 160,
            height: 160,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppColors.sageLight.withValues(alpha: 0.1),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
        widget.child,
      ],
    );
  }
}

class _EcoParticlePainter extends CustomPainter {
  _EcoParticlePainter({required this.progress});
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final random = Random(42);
    final paint = Paint()..style = PaintingStyle.fill;

    for (var i = 0; i < 22; i++) {
      final x = random.nextDouble() * size.width;
      final baseY = random.nextDouble() * size.height;
      final y = (baseY + progress * size.height * 0.25) % size.height;
      final alpha = 0.06 + random.nextDouble() * 0.1;
      paint.color = AppColors.sageLight.withValues(alpha: alpha);
      canvas.drawCircle(Offset(x, y), 1.5 + random.nextDouble() * 2.5, paint);
    }

    final leafPaint = Paint()
      ..color = AppColors.sage.withValues(alpha: 0.05)
      ..style = PaintingStyle.fill;

    for (var i = 0; i < 8; i++) {
      final x = (size.width * 0.12 * i + progress * 50) % size.width;
      final y = size.height * (0.08 + 0.12 * i);
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, y), width: 10, height: 18),
        leafPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _EcoParticlePainter oldDelegate) =>
      oldDelegate.progress != progress;
}
