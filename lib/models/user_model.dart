import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:p021/core/constants/firestore_fields.dart';

class UserModel {
  const UserModel({
    required this.id,
    required this.fullName,
    required this.positionName,
    required this.department,
    required this.workField,
    this.nfcUid,
    this.qrId,
    this.qrCodeData,
    this.phone,
    this.email,
    this.profilePhoto,
    this.idCardUrl,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String? nfcUid;
  final String? qrId;
  final String? qrCodeData;
  final String fullName;
  final String positionName;
  final String department;
  final String workField;
  final String? phone;
  final String? email;
  final String? profilePhoto;
  final String? idCardUrl;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data()! as Map<String, dynamic>;
    return UserModel(
      id: doc.id,
      nfcUid: data[FirestoreFields.nfcUid] as String?,
      qrId: data[FirestoreFields.qrId] as String?,
      qrCodeData: data[FirestoreFields.qrCodeData] as String?,
      fullName: data[FirestoreFields.fullName] as String? ?? '',
      positionName: data[FirestoreFields.positionName] as String? ?? '',
      department: data[FirestoreFields.department] as String? ?? '',
      workField: data[FirestoreFields.workField] as String? ?? '',
      phone: data[FirestoreFields.phone] as String?,
      email: data[FirestoreFields.email] as String?,
      profilePhoto: data[FirestoreFields.profilePhoto] as String?,
      idCardUrl: data[FirestoreFields.idCardUrl] as String?,
      createdAt: (data[FirestoreFields.createdAt] as Timestamp?)?.toDate(),
      updatedAt: (data[FirestoreFields.updatedAt] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      if (nfcUid != null) FirestoreFields.nfcUid: nfcUid,
      if (qrId != null) FirestoreFields.qrId: qrId,
      if (qrCodeData != null) FirestoreFields.qrCodeData: qrCodeData,
      FirestoreFields.fullName: fullName,
      FirestoreFields.positionName: positionName,
      FirestoreFields.department: department,
      FirestoreFields.workField: workField,
      if (phone != null) FirestoreFields.phone: phone,
      if (email != null) FirestoreFields.email: email,
      if (profilePhoto != null) FirestoreFields.profilePhoto: profilePhoto,
      if (idCardUrl != null) FirestoreFields.idCardUrl: idCardUrl,
      FirestoreFields.createdAt: createdAt != null
          ? Timestamp.fromDate(createdAt!)
          : FieldValue.serverTimestamp(),
      FirestoreFields.updatedAt: FieldValue.serverTimestamp(),
    };
  }

  UserModel copyWith({
    String? nfcUid,
    String? qrId,
    String? qrCodeData,
    String? fullName,
    String? positionName,
    String? department,
    String? workField,
    String? phone,
    String? email,
    String? profilePhoto,
    String? idCardUrl,
  }) {
    return UserModel(
      id: id,
      nfcUid: nfcUid ?? this.nfcUid,
      qrId: qrId ?? this.qrId,
      qrCodeData: qrCodeData ?? this.qrCodeData,
      fullName: fullName ?? this.fullName,
      positionName: positionName ?? this.positionName,
      department: department ?? this.department,
      workField: workField ?? this.workField,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      profilePhoto: profilePhoto ?? this.profilePhoto,
      idCardUrl: idCardUrl ?? this.idCardUrl,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
