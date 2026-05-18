import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:p021/core/utils/nfc_uid_utils.dart';
import 'package:p021/models/scan_result.dart';
import 'package:p021/models/scan_type.dart';
import 'package:p021/providers/scan_provider.dart';
import 'package:p021/routes/app_routes.dart';
import 'package:p021/shared/backgrounds/eco_background.dart';
import 'package:p021/theme/colors.dart';
import 'package:p021/theme/typography.dart';
import 'package:nfc_manager/nfc_manager.dart';

class NfcScanScreen extends ConsumerStatefulWidget {
  const NfcScanScreen({super.key});

  @override
  ConsumerState<NfcScanScreen> createState() => _NfcScanScreenState();
}

class _NfcScanScreenState extends ConsumerState<NfcScanScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  bool _processing = false;
  bool _nfcAvailable = true;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
    _startNfc();
  }

  Future<void> _startNfc() async {
    final available = await NfcManager.instance.isAvailable();
    if (!available) {
      setState(() => _nfcAvailable = false);
      return;
    }
    await NfcManager.instance.startSession(
      onDiscovered: _onTagDiscovered,
    );
  }

  Future<void> _onTagDiscovered(NfcTag tag) async {
    if (_processing) return;
    setState(() => _processing = true);

    final uid = NfcUidUtils.extractUid(tag.data);
    await NfcManager.instance.stopSession();

    if (uid == null || !mounted) {
      setState(() => _processing = false);
      _showError('Could not read NFC UID');
      return;
    }

    final result = await ref.read(scanControllerProvider.notifier).processScan(
          scanType: ScanType.nfc,
          nfcUid: uid,
        );

    if (!mounted) return;
    _handleResult(result, uid: uid);
  }

  void _handleResult(ScanResult? result, {required String uid}) {
    switch (result) {
      case ScanSuccess(:final user, :final timestamp):
        context.push(AppRoutes.success, extra: {
          'user': user,
          'timestamp': timestamp,
          'scanType': ScanType.nfc,
        });
      case ScanDuplicate(:final user):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${user.fullName} — already scanned recently')),
        );
        _startNfc();
      case ScanNotFound():
        context.push(AppRoutes.register, extra: {
          'nfcUid': uid,
          'scanType': ScanType.nfc,
        });
      case ScanError(:final message):
        _showError(message);
      case null:
        break;
    }
  }

  void _showError(String msg) {
    setState(() => _processing = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    _startNfc();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    NfcManager.instance.stopSession();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return EcoBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.pop(),
          ),
          title: const Text('NFC Scan'),
        ),
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          if (!_nfcAvailable)
                            Text(
                              'NFC is not available on this device',
                              style: AppTypography.bodyLarge(context),
                              textAlign: TextAlign.center,
                            )
                          else ...[
                            AnimatedBuilder(
                              animation: _pulseController,
                              builder: (context, child) {
                                final scale =
                                    1.0 + (_pulseController.value * 0.08);
                                final glow =
                                    20.0 + (_pulseController.value * 30);
                                return Transform.scale(
                                  scale: scale,
                                  alignment: Alignment.center,
                                  child: Container(
                                    width: 200,
                                    height: 200,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: RadialGradient(
                                        colors: [
                                          AppColors.accentGreen
                                              .withValues(alpha: 0.4),
                                          AppColors.primaryGreen
                                              .withValues(alpha: 0.1),
                                          Colors.transparent,
                                        ],
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppColors.accentGreen
                                              .withValues(alpha: 0.5),
                                          blurRadius: glow,
                                          spreadRadius: glow / 4,
                                        ),
                                      ],
                                    ),
                                    child: const Icon(
                                      Icons.nfc,
                                      size: 80,
                                      color: AppColors.accentGreen,
                                    ),
                                  ),
                                );
                              },
                            ),
                            const SizedBox(height: 32),
                            Text(
                              'Tap NFC Card',
                              style: AppTypography.displayMedium(context),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Hold card near device',
                              style: AppTypography.bodyMedium(context),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 24),
                            if (_processing)
                              const CircularProgressIndicator(
                                color: AppColors.cyan,
                              )
                            else
                              Text(
                                'Waiting for card...',
                                style: AppTypography.bodyMedium(context),
                                textAlign: TextAlign.center,
                              ),
                          ],
                        ],
                      )
                          .animate()
                          .fadeIn(),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
