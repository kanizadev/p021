import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:p021/core/utils/platform_utils.dart';
import 'package:p021/theme/colors.dart';
import 'package:p021/theme/typography.dart';

/// Shown on web/desktop where NFC and camera scanning are unavailable.
class ScannerPlatformBanner extends StatelessWidget {
  const ScannerPlatformBanner({super.key});

  @override
  Widget build(BuildContext context) {
    if (PlatformUtils.supportsHardwareScanning) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.sageDeep.withValues(alpha: 0.45),
                  AppColors.glass08,
                ],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.sageLight.withValues(alpha: 0.35),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.sage.withValues(alpha: 0.15),
                  ),
                  child: const Icon(
                    Icons.phone_android,
                    color: AppColors.sageLight,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Scanner unavailable',
                        style: AppTypography.sectionTitle(context),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'NFC and QR need an Android device. Use this screen for '
                        'dashboard, users, and exports.',
                        style: AppTypography.bodyMedium(context),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
