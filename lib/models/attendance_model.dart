import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:p021/core/constants/firestore_fields.dart';
import 'package:p021/models/scan_type.dart';

class AttendanceModel {
  const AttendanceModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.workField,
    required this.scanType,
    required this.timestamp,
    required this.date,
    required this.sessionId,
    this.positionName,
    this.department,
  });

  final String id;
  final String userId;
  final String userName;
  final String workField;
  final ScanType scanType;
  final DateTime timestamp;
  final String date;
  final String sessionId;
  final String? positionName;
  final String? department;

  factory AttendanceModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data()! as Map<String, dynamic>;
    return AttendanceModel(
      id: doc.id,
      userId: data[FirestoreFields.userId] as String? ?? '',
      userName: data[FirestoreFields.userName] as String? ?? '',
      workField: data[FirestoreFields.workField] as String? ?? '',
      scanType: ScanType.fromString(data[FirestoreFields.scanType] as String? ?? 'nfc'),
      timestamp: (data[FirestoreFields.timestamp] as Timestamp).toDate(),
      date: data[FirestoreFields.date] as String? ?? '',
      sessionId: data[FirestoreFields.sessionId] as String? ?? '',
      positionName: data[FirestoreFields.positionName] as String?,
      department: data[FirestoreFields.department] as String?,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      FirestoreFields.userId: userId,
      FirestoreFields.userName: userName,
      FirestoreFields.workField: workField,
      FirestoreFields.scanType: scanType.value,
      FirestoreFields.timestamp: Timestamp.fromDate(timestamp),
      FirestoreFields.date: date,
      FirestoreFields.sessionId: sessionId,
      if (positionName != null) FirestoreFields.positionName: positionName,
      if (department != null) FirestoreFields.department: department,
    };
  }
}
