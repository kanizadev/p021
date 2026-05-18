import 'package:flutter/foundation.dart';

class PlatformUtils {
  PlatformUtils._();

  /// NFC + camera QR scanning require a mobile device.
  static bool get supportsHardwareScanning {
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
  }

  static bool get isAdminPreviewPlatform =>
      kIsWeb || defaultTargetPlatform == TargetPlatform.windows;
}
