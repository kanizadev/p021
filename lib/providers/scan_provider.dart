import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:p021/models/scan_result.dart';
import 'package:p021/models/scan_type.dart';
import 'package:p021/providers/repository_providers.dart';
import 'package:p021/providers/session_provider.dart';

enum ScanMode { nfc, qr }

final scanModeProvider = StateProvider<ScanMode>((ref) => ScanMode.nfc);

final scanControllerProvider =
    StateNotifierProvider<ScanController, AsyncValue<ScanResult?>>((ref) {
  return ScanController(ref);
});

class ScanController extends StateNotifier<AsyncValue<ScanResult?>> {
  ScanController(this._ref) : super(const AsyncData(null));
  final Ref _ref;

  Future<ScanResult?> processScan({
    required ScanType scanType,
    String? nfcUid,
    String? qrId,
    String? userId,
  }) async {
    state = const AsyncLoading();
    ScanResult? result;
    state = await AsyncValue.guard(() async {
      var session = _ref.read(activeSessionProvider).valueOrNull;
      session ??= await _ref.read(sessionControllerProvider.notifier).ensureDefault();
      if (session == null) throw Exception('No active session');

      result = await _ref.read(attendanceRepositoryProvider).recordScan(
            scanType: scanType,
            nfcUid: nfcUid,
            qrId: qrId,
            userId: userId,
            sessionId: session.id,
          );
      return result;
    });
    return result ?? state.valueOrNull;
  }

  void reset() => state = const AsyncData(null);
}
