import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:p021/core/utils/qr_payload_utils.dart';
import 'package:p021/models/scan_result.dart';
import 'package:p021/models/scan_type.dart';
import 'package:p021/providers/scan_provider.dart';
import 'package:p021/routes/app_routes.dart';
import 'package:p021/shared/backgrounds/eco_background.dart';
import 'package:p021/theme/colors.dart';
import 'package:p021/theme/typography.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class QrScanScreen extends ConsumerStatefulWidget {
  const QrScanScreen({super.key});

  @override
  ConsumerState<QrScanScreen> createState() => _QrScanScreenState();
}

class _QrScanScreenState extends ConsumerState<QrScanScreen>
    with SingleTickerProviderStateMixin {
  final _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.normal,
    facing: CameraFacing.back,
  );
  late final AnimationController _laserController;
  bool _processing = false;
  DateTime? _lastScan;

  @override
  void initState() {
    super.initState();
    _laserController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_processing) return;
    final barcode = capture.barcodes.firstOrNull;
    final raw = barcode?.rawValue;
    if (raw == null || raw.isEmpty) return;

    final now = DateTime.now();
    if (_lastScan != null && now.difference(_lastScan!).inSeconds < 2) return;
    _lastScan = now;
    _processing = true;

    final payload = QrPayloadUtils.decode(raw);

    final result = await ref.read(scanControllerProvider.notifier).processScan(
          scanType: ScanType.qr,
          qrId: payload.qrId,
          userId: payload.userId,
        );

    if (!mounted) return;
    _processing = false;
    _handleResult(result, raw: raw);
  }

  void _handleResult(ScanResult? result, {required String raw}) {
    switch (result) {
      case ScanSuccess(:final user, :final timestamp):
        context.push(AppRoutes.success, extra: {
          'user': user,
          'timestamp': timestamp,
          'scanType': ScanType.qr,
        });
      case ScanDuplicate(:final user):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${user.fullName} — already scanned recently')),
        );
      case ScanNotFound():
        final payload = QrPayloadUtils.decode(raw);
        context.push(AppRoutes.register, extra: {
          'qrId': payload.qrId,
          'scanType': ScanType.qr,
        });
      case ScanError(:final message):
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
      case null:
        break;
    }
  }

  @override
  void dispose() {
    _laserController.dispose();
    _controller.dispose();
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
          title: const Text('QR ID Card Scan'),
          actions: [
            IconButton(
              icon: ValueListenableBuilder(
                valueListenable: _controller,
                builder: (context, state, _) {
                  return Icon(
                    state.torchState == TorchState.on
                        ? Icons.flash_on
                        : Icons.flash_off,
                  );
                },
              ),
              onPressed: () => _controller.toggleTorch(),
            ),
          ],
        ),
        body: Stack(
          fit: StackFit.expand,
          children: [
            MobileScanner(
              controller: _controller,
              onDetect: _onDetect,
            ),
            CustomPaint(painter: _ScanOverlayPainter()),
            AnimatedBuilder(
              animation: _laserController,
              builder: (context, _) {
                return Align(
                  alignment: Alignment(0, -0.3 + _laserController.value * 0.6),
                  child: Container(
                    width: MediaQuery.sizeOf(context).width * 0.7,
                    height: 2,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          AppColors.cyan.withValues(alpha: 0.9),
                          Colors.transparent,
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.cyan.withValues(alpha: 0.6),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            Positioned(
              bottom: 48,
              left: 24,
              right: 24,
              child: Column(
                children: [
                  Text(
                    'Scan printed QR on ID card',
                    style: AppTypography.titleLarge(context),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Point camera at physical ID card',
                    style: AppTypography.bodyMedium(context),
                    textAlign: TextAlign.center,
                  ),
                ],
              ).animate().fadeIn(),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScanOverlayPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.black.withValues(alpha: 0.5);
    final holeSize = size.width * 0.72;
    final left = (size.width - holeSize) / 2;
    final top = size.height * 0.22;

    final path = Path()
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height))
      ..addRRect(RRect.fromRectAndRadius(
        Rect.fromLTWH(left, top, holeSize, holeSize * 0.65),
        const Radius.circular(20),
      ))
      ..fillType = PathFillType.evenOdd;
    canvas.drawPath(path, paint);

    final borderPaint = Paint()
      ..color = AppColors.cyan
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(left, top, holeSize, holeSize * 0.65),
        const Radius.circular(20),
      ),
      borderPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
