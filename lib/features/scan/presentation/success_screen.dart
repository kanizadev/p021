import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:p021/core/utils/date_utils.dart';
import 'package:p021/models/scan_type.dart';
import 'package:p021/models/user_model.dart';
import 'package:p021/routes/app_routes.dart';
import 'package:p021/shared/backgrounds/eco_background.dart';
import 'package:p021/shared/widgets/glass_card.dart';
import 'package:p021/theme/colors.dart';
import 'package:p021/theme/typography.dart';

class SuccessScreen extends StatelessWidget {
  const SuccessScreen({
    super.key,
    required this.user,
    required this.timestamp,
    required this.scanType,
  });

  final UserModel user;
  final DateTime timestamp;
  final ScanType scanType;

  @override
  Widget build(BuildContext context) {
    return EcoBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const SizedBox(height: 24),
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.success.withValues(alpha: 0.2),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.accentGreen.withValues(alpha: 0.5),
                        blurRadius: 40,
                        spreadRadius: 10,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.check_circle,
                    size: 80,
                    color: AppColors.success,
                  ),
                )
                    .animate()
                    .scale(begin: const Offset(0.5, 0.5), curve: Curves.elasticOut)
                    .fadeIn(),
                const SizedBox(height: 32),
                Text(
                  'Attendance Recorded',
                  style: AppTypography.displayMedium(context),
                ).animate().fadeIn(delay: 200.ms),
                const SizedBox(height: 8),
                Text(
                  user.fullName,
                  style: AppTypography.displayLarge(context).copyWith(fontSize: 26),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ).animate().fadeIn(delay: 300.ms),
                const SizedBox(height: 24),
                GlassCard(
                  glow: true,
                  child: Column(
                    children: [
                      _InfoRow(
                        icon: Icons.badge_outlined,
                        label: user.positionName,
                      ),
                      _InfoRow(
                        icon: Icons.business_outlined,
                        label: '${user.department} • ${user.workField}',
                      ),
                      _InfoRow(
                        icon: scanType == ScanType.nfc ? Icons.nfc : Icons.qr_code,
                        label: 'Scan: ${scanType.value.toUpperCase()}',
                      ),
                      _InfoRow(
                        icon: Icons.access_time,
                        label: AppDateUtils.formatDisplay(timestamp),
                      ),
                    ],
                  ),
                ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.1, end: 0),
                const SizedBox(height: 32),
                GradientGlassButton(
                  label: 'Scan Next',
                  icon: Icons.qr_code_scanner,
                  onPressed: () => context.go(AppRoutes.home),
                ),
                const SizedBox(height: 12),
                TextButton.icon(
                  onPressed: () => context.push(
                    '${AppRoutes.idCard}/${user.id}',
                    extra: user,
                  ),
                  icon: const Icon(Icons.badge_outlined, size: 20),
                  label: const Text('View ID Card'),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: AppColors.cyan, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: AppTypography.bodyLarge(context),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
