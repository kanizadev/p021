import 'package:p021/models/user_model.dart';

sealed class ScanResult {}

class ScanSuccess extends ScanResult {
  ScanSuccess({required this.user, required this.timestamp});
  final UserModel user;
  final DateTime timestamp;
}

class ScanNotFound extends ScanResult {
  ScanNotFound({this.nfcUid, this.qrId});
  final String? nfcUid;
  final String? qrId;
}

class ScanDuplicate extends ScanResult {
  ScanDuplicate({required this.user});
  final UserModel user;
}

class ScanError extends ScanResult {
  ScanError(this.message);
  final String message;
}
