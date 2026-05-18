import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:p021/core/utils/platform_utils.dart';
import 'package:p021/providers/scan_provider.dart';
import 'package:p021/providers/session_provider.dart';
import 'package:p021/routes/app_routes.dart';
import 'package:p021/shared/backgrounds/eco_background.dart';
import 'package:p021/shared/widgets/branding_header.dart';
import 'package:p021/shared/widgets/glass_card.dart';
import 'package:p021/shared/widgets/scan_mode_selector.dart';
import 'package:p021/shared/widgets/scanner_platform_banner.dart';
import 'package:p021/shared/widgets/section_header.dart';
import 'package:p021/theme/colors.dart';
import 'package:p021/theme/typography.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scanMode = ref.watch(scanModeProvider);
    final session = ref.watch(activeSessionProvider);

    return EcoBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('P021 Attendance'),
          actions: [
            IconButton(
              icon: const Icon(Icons.dashboard_outlined),
              tooltip: 'Dashboard',
              onPressed: () => context.push(AppRoutes.dashboard),
            ),
            IconButton(
              icon: const Icon(Icons.settings_outlined),
              tooltip: 'Settings',
              onPressed: () => context.push(AppRoutes.settings),
            ),
          ],
        ),
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final crossAxisCount = constraints.maxWidth > 600 ? 3 : 2;
              final aspectRatio = crossAxisCount == 3 ? 1.05 : 0.9;

              return CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const BrandingHeader(compact: true)
                              .animate()
                              .fadeIn()
                              .slideY(begin: 0.05, end: 0),
                          const SizedBox(height: 20),
                          const ScannerPlatformBanner(),
                          session.when(
                            data: (s) => GlassCard(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                              animated: false,
                              child: Row(
                                children: [
                                  Container(
                                    width: 10,
                                    height: 10,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: s != null
                                          ? AppColors.success
                                          : AppColors.textSecondary,
                                      boxShadow: s != null
                                          ? [
                                              BoxShadow(
                                                color: AppColors.success
                                                    .withValues(alpha: 0.5),
                                                blurRadius: 8,
                                              ),
                                            ]
                                          : null,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Active session',
                                          style:
                                              AppTypography.overline(context),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          s?.title ?? 'No session selected',
                                          style: AppTypography.bodyLarge(
                                            context,
                                          ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                  StatusChip(
                                    label: s != null ? 'Live' : 'Idle',
                                    active: s != null,
                                  ),
                                ],
                              ),
                            ),
                            loading: () => const SizedBox(height: 56),
                            error: (_, __) => const SizedBox(),
                          ),
                          const SizedBox(height: 24),
                          SectionHeader(
                            title: 'Scan mode',
                            subtitle: 'Choose how to check in attendees',
                          ),
                          ScanModeSelector(
                            mode: scanMode,
                            onChanged: (m) =>
                                ref.read(scanModeProvider.notifier).state = m,
                          ),
                          const SizedBox(height: 8),
                          const SectionHeader(title: 'Quick actions'),
                        ],
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    sliver: SliverGrid(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        mainAxisSpacing: 14,
                        crossAxisSpacing: 14,
                        childAspectRatio: aspectRatio,
                      ),
                      delegate: SliverChildListDelegate([
                        _ScanTile(
                          icon: Icons.nfc,
                          label: 'NFC Scan',
                          subtitle: 'Tap NFC card',
                          color: AppColors.sage,
                          onTap: () => context.push(AppRoutes.nfcScan),
                          delay: 0,
                        ),
                        _ScanTile(
                          icon: Icons.qr_code_scanner,
                          label: 'QR Scan',
                          subtitle: 'Scan printed ID',
                          color: AppColors.sageLight,
                          onTap: () => context.push(AppRoutes.qrScan),
                          delay: 100,
                        ),
                        _ScanTile(
                          icon: Icons.people_outline,
                          label: 'Users',
                          subtitle: 'Manage profiles',
                          color: AppColors.sageMuted,
                          onTap: () => context.push(AppRoutes.users),
                          delay: 200,
                        ),
                        _ScanTile(
                          icon: Icons.history,
                          label: 'Attendance',
                          subtitle: 'View records',
                          color: AppColors.sageDark,
                          onTap: () => context.push(AppRoutes.attendance),
                          delay: 300,
                        ),
                      ]),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                    sliver: SliverToBoxAdapter(
                      child: GradientGlassButton(
                        label: scanMode == ScanMode.nfc
                            ? 'Start NFC Scan'
                            : 'Start QR Scan',
                        icon: scanMode == ScanMode.nfc
                            ? Icons.nfc
                            : Icons.qr_code_scanner,
                        onPressed: () {
                          if (!PlatformUtils.supportsHardwareScanning) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Connect an Android device for NFC and QR scanning.',
                                ),
                              ),
                            );
                            return;
                          }
                          context.push(
                            scanMode == ScanMode.nfc
                                ? AppRoutes.nfcScan
                                : AppRoutes.qrScan,
                          );
                        },
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ScanTile extends StatelessWidget {
  const _ScanTile({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.color,
    required this.onTap,
    required this.delay,
  });

  final IconData icon;
  final String label;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;
  final int delay;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      onTap: onTap,
      glow: true,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  color.withValues(alpha: 0.22),
                  color.withValues(alpha: 0.06),
                ],
              ),
              border: Border.all(color: color.withValues(alpha: 0.4)),
            ),
            child: Icon(icon, size: 26, color: color),
          ),
          const SizedBox(height: 12),
          Text(
            label,
            style: AppTypography.titleLarge(context).copyWith(fontSize: 15),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: AppTypography.label(context).copyWith(
              color: AppColors.textSecondary,
              fontSize: 11,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    )
        .animate()
        .fadeIn(delay: Duration(milliseconds: delay))
        .slideY(begin: 0.08, end: 0, curve: Curves.easeOutCubic);
  }
}
