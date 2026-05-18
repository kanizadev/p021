import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:p021/core/constants/app_constants.dart';
import 'package:p021/core/constants/firestore_fields.dart';
import 'package:p021/core/services/duplicate_scan_guard.dart';
import 'package:p021/core/services/firebase_service.dart';
import 'package:p021/core/utils/date_utils.dart';
import 'package:p021/models/attendance_model.dart';
import 'package:p021/models/scan_result.dart';
import 'package:p021/models/scan_type.dart';
import 'package:p021/models/user_model.dart';
import 'package:p021/repositories/user_repository.dart';

class AttendanceRepository {
  AttendanceRepository({
    FirebaseFirestore? firestore,
    UserRepository? userRepository,
    DuplicateScanGuard? duplicateGuard,
  })  : _firestore = firestore ?? FirebaseService.firestore,
        _userRepository = userRepository ?? UserRepository(),
        _duplicateGuard = duplicateGuard ?? DuplicateScanGuard();

  final FirebaseFirestore _firestore;
  final UserRepository _userRepository;
  final DuplicateScanGuard _duplicateGuard;

  CollectionReference<Map<String, dynamic>> get _attendance =>
      _firestore.collection(AppConstants.attendanceCollection);

  Future<UserModel?> resolveUser({
    String? nfcUid,
    String? qrId,
    String? userId,
  }) async {
    if (userId != null && userId.isNotEmpty) {
      final byId = await _userRepository.findById(userId);
      if (byId != null) return byId;
    }
    if (nfcUid != null && nfcUid.isNotEmpty) {
      return _userRepository.findByNfcUid(nfcUid);
    }
    if (qrId != null && qrId.isNotEmpty) {
      return _userRepository.findByQrId(qrId);
    }
    return null;
  }

  Future<bool> hasRecentAttendance(String userId) async {
    final snap = await _attendance
        .where(FirestoreFields.userId, isEqualTo: userId)
        .orderBy(FirestoreFields.timestamp, descending: true)
        .limit(1)
        .get();

    if (snap.docs.isEmpty) return false;
    final last = (snap.docs.first.data()[FirestoreFields.timestamp] as Timestamp)
        .toDate();
    return DateTime.now().difference(last).inSeconds <
        AppConstants.duplicateScanWindowSeconds;
  }

  Future<ScanResult> recordScan({
    required ScanType scanType,
    String? nfcUid,
    String? qrId,
    String? userId,
    required String sessionId,
  }) async {
    try {
      final user = await resolveUser(
        nfcUid: nfcUid,
        qrId: qrId,
        userId: userId,
      );

      if (user == null) {
        return ScanNotFound(nfcUid: nfcUid, qrId: qrId);
      }

      if (_duplicateGuard.isDuplicate(user.id) ||
          await hasRecentAttendance(user.id)) {
        return ScanDuplicate(user: user);
      }

      final now = DateTime.now();
      final record = AttendanceModel(
        id: '',
        userId: user.id,
        userName: user.fullName,
        workField: user.workField,
        scanType: scanType,
        timestamp: now,
        date: AppDateUtils.formatDate(now),
        sessionId: sessionId,
        positionName: user.positionName,
        department: user.department,
      );

      await _attendance.add(record.toFirestore());
      _duplicateGuard.markScanned(user.id);

      return ScanSuccess(user: user, timestamp: now);
    } catch (e) {
      return ScanError(e.toString());
    }
  }

  Stream<List<AttendanceModel>> watchAttendance({
    String? date,
    ScanType? scanType,
    String? workField,
    String? searchQuery,
    int limit = 100,
  }) {
    Query<Map<String, dynamic>> query = _attendance;

    if (date != null && date.isNotEmpty) {
      query = query.where(FirestoreFields.date, isEqualTo: date);
    }

    return query
        .orderBy(FirestoreFields.timestamp, descending: true)
        .limit(limit)
        .snapshots()
        .map((snap) {
      var records =
          snap.docs.map(AttendanceModel.fromFirestore).toList();

      if (scanType != null) {
        records = records.where((r) => r.scanType == scanType).toList();
      }
      if (workField != null && workField.isNotEmpty) {
        records =
            records.where((r) => r.workField == workField).toList();
      }
      if (searchQuery != null && searchQuery.isNotEmpty) {
        final q = searchQuery.toLowerCase();
        records = records
            .where((r) => r.userName.toLowerCase().contains(q))
            .toList();
      }
      return records;
    });
  }

  Future<List<AttendanceModel>> fetchForExport({
    required DateTime start,
    required DateTime end,
    ScanType? scanType,
    String? workField,
  }) async {
    final startDate = AppDateUtils.formatDate(start);
    final endDate = AppDateUtils.formatDate(end);

    final snap = await _attendance
        .where(FirestoreFields.date, isGreaterThanOrEqualTo: startDate)
        .where(FirestoreFields.date, isLessThanOrEqualTo: endDate)
        .orderBy(FirestoreFields.date)
        .orderBy(FirestoreFields.timestamp, descending: true)
        .get();

    var records = snap.docs.map(AttendanceModel.fromFirestore).toList();

    if (scanType != null) {
      records = records.where((r) => r.scanType == scanType).toList();
    }
    if (workField != null && workField.isNotEmpty) {
      records = records.where((r) => r.workField == workField).toList();
    }
    return records;
  }

  Future<int> getTodayCount() async {
    final today = AppDateUtils.formatDate(DateTime.now());
    final snap = await _attendance
        .where(FirestoreFields.date, isEqualTo: today)
        .count()
        .get();
    return snap.count ?? 0;
  }

  Stream<int> watchTodayCount() {
    final today = AppDateUtils.formatDate(DateTime.now());
    return _attendance
        .where(FirestoreFields.date, isEqualTo: today)
        .snapshots()
        .map((s) => s.docs.length);
  }

  Future<Map<String, int>> getLast7DaysCounts() async {
    final result = <String, int>{};
    final now = DateTime.now();
    for (var i = 6; i >= 0; i--) {
      final day = now.subtract(Duration(days: i));
      final dateStr = AppDateUtils.formatDate(day);
      final snap = await _attendance
          .where(FirestoreFields.date, isEqualTo: dateStr)
          .count()
          .get();
      result[dateStr] = snap.count ?? 0;
    }
    return result;
  }
}
