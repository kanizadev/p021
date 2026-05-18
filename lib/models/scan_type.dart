enum ScanType {
  nfc('nfc'),
  qr('qr');

  const ScanType(this.value);
  final String value;

  static ScanType fromString(String value) {
    return ScanType.values.firstWhere(
      (e) => e.value == value,
      orElse: () => ScanType.nfc,
    );
  }
}
