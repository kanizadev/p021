import 'dart:convert';

import 'package:p021/core/constants/app_constants.dart';
import 'package:uuid/uuid.dart';

class QrPayloadUtils {
  QrPayloadUtils._();

  static String generateQrId() {
    final raw = const Uuid().v4().replaceAll('-', '').substring(0, 8).toUpperCase();
    return '${AppConstants.qrIdPrefix}$raw';
  }

  static String encode({required String qrId, required String userId}) {
    return jsonEncode({
      'v': AppConstants.qrVersion,
      'qrId': qrId,
      'userId': userId,
    });
  }

  static ({String? qrId, String? userId}) decode(String raw) {
    final trimmed = raw.trim();
    try {
      final map = jsonDecode(trimmed) as Map<String, dynamic>;
      if (map['v'] == AppConstants.qrVersion) {
        return (
          qrId: map['qrId'] as String?,
          userId: map['userId'] as String?,
        );
      }
    } catch (_) {
      // Fallback: treat raw as qrId
    }
    return (qrId: trimmed, userId: null);
  }
}
