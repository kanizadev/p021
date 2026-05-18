class DuplicateScanGuard {
  final Map<String, DateTime> _lastScanByUser = {};

  bool isDuplicate(String userId, {int windowSeconds = 30}) {
    final last = _lastScanByUser[userId];
    if (last == null) return false;
    return DateTime.now().difference(last).inSeconds < windowSeconds;
  }

  void markScanned(String userId) {
    _lastScanByUser[userId] = DateTime.now();
  }

  void clear() => _lastScanByUser.clear();
}
