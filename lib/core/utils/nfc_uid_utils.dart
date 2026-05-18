class NfcUidUtils {
  NfcUidUtils._();

  static String? extractUid(dynamic tagData) {
    if (tagData is! Map) return null;

    final candidates = [
      tagData['nfca'],
      tagData['nfcb'],
      tagData['nfcf'],
      tagData['nfcv'],
      tagData['mifareclassic'],
      tagData['mifareultralight'],
      tagData['isodep'],
    ];

    for (final tech in candidates) {
      if (tech is Map && tech['identifier'] != null) {
        return _normalizeIdentifier(tech['identifier']);
      }
    }
    return null;
  }

  static String? _normalizeIdentifier(dynamic identifier) {
    if (identifier is String) {
      return identifier.replaceAll(':', '').toUpperCase();
    }
    if (identifier is List) {
      final bytes = identifier.whereType<int>().toList();
      if (bytes.isEmpty) return null;
      return bytes
          .map((b) => b.toRadixString(16).padLeft(2, '0'))
          .join()
          .toUpperCase();
    }
    return null;
  }
}
