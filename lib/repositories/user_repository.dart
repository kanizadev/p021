import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:p021/core/constants/app_constants.dart';
import 'package:p021/core/constants/firestore_fields.dart';
import 'package:p021/core/services/firebase_service.dart';
import 'package:p021/core/utils/qr_payload_utils.dart';
import 'package:p021/models/user_model.dart';

class UserRepository {
  UserRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseService.firestore;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection(AppConstants.usersCollection);

  Future<UserModel?> findByNfcUid(String nfcUid) async {
    final snap = await _users
        .where(FirestoreFields.nfcUid, isEqualTo: nfcUid)
        .limit(1)
        .get();
    if (snap.docs.isEmpty) return null;
    return UserModel.fromFirestore(snap.docs.first);
  }

  Future<UserModel?> findByQrId(String qrId) async {
    final snap = await _users
        .where(FirestoreFields.qrId, isEqualTo: qrId)
        .limit(1)
        .get();
    if (snap.docs.isEmpty) return null;
    return UserModel.fromFirestore(snap.docs.first);
  }

  Future<UserModel?> findById(String userId) async {
    final doc = await _users.doc(userId).get();
    if (!doc.exists) return null;
    return UserModel.fromFirestore(doc);
  }

  Stream<List<UserModel>> watchUsers({String? searchQuery}) {
    return _users
        .orderBy(FirestoreFields.fullName)
        .snapshots()
        .map((snap) {
      var users = snap.docs.map(UserModel.fromFirestore).toList();
      if (searchQuery != null && searchQuery.isNotEmpty) {
        final q = searchQuery.toLowerCase();
        users = users.where((u) {
          return u.fullName.toLowerCase().contains(q) ||
              u.department.toLowerCase().contains(q) ||
              u.workField.toLowerCase().contains(q) ||
              (u.qrId?.toLowerCase().contains(q) ?? false);
        }).toList();
      }
      return users;
    });
  }

  Future<int> getUserCount() async {
    final snap = await _users.count().get();
    return snap.count ?? 0;
  }

  Future<UserModel> createUser({
    required String fullName,
    required String positionName,
    required String department,
    required String workField,
    String? phone,
    String? email,
    String? nfcUid,
    String? profilePhotoUrl,
  }) async {
    final docRef = _users.doc();
    final qrId = QrPayloadUtils.generateQrId();
    final qrCodeData = QrPayloadUtils.encode(qrId: qrId, userId: docRef.id);

    final user = UserModel(
      id: docRef.id,
      nfcUid: nfcUid,
      qrId: qrId,
      qrCodeData: qrCodeData,
      fullName: fullName,
      positionName: positionName,
      department: department,
      workField: workField,
      phone: phone,
      email: email,
      profilePhoto: profilePhotoUrl,
      createdAt: DateTime.now(),
    );

    await docRef.set(user.toFirestore());
    return user;
  }

  Future<void> updateUser(UserModel user) async {
    await _users.doc(user.id).update(user.toFirestore());
  }

  Future<void> updateIdCardUrl(String userId, String url) async {
    await _users.doc(userId).update({
      FirestoreFields.idCardUrl: url,
      FirestoreFields.updatedAt: FieldValue.serverTimestamp(),
    });
  }
}
