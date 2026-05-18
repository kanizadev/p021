import 'package:flutter/material.dart';
import 'package:p021/theme/colors.dart';

class GlassStyles {
  GlassStyles._();

  static BoxDecoration card({double radius = 20, bool glow = false}) {
    return BoxDecoration(
      borderRadius: BorderRadius.circular(radius),
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0x38C5D4B8),
          AppColors.glass15,
          AppColors.glass08,
        ],
        stops: [0.0, 0.35, 1.0],
      ),
      border: Border.all(color: AppColors.glassBorder, width: 1),
      boxShadow: glow
          ? [
              BoxShadow(
                color: AppColors.sage.withValues(alpha: 0.22),
                blurRadius: 28,
                spreadRadius: 0,
                offset: const Offset(0, 8),
              ),
              BoxShadow(
                color: AppColors.sageGlow.withValues(alpha: 0.08),
                blurRadius: 48,
                spreadRadius: 4,
              ),
            ]
          : [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.2),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
    );
  }

  static BoxDecoration gradientBorder({double radius = 20}) {
    return BoxDecoration(
      borderRadius: BorderRadius.circular(radius),
      gradient: const LinearGradient(
        colors: [
          AppColors.sageLight,
          AppColors.sage,
          AppColors.sageDark,
        ],
      ),
    );
  }
}
