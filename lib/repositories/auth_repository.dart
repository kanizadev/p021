import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:p021/core/constants/app_constants.dart';
import 'package:p021/core/constants/firestore_fields.dart';
import 'package:p021/core/services/firebase_service.dart';

class AuthRepository {
  AuthRepository({FirebaseAuth? auth, FirebaseFirestore? firestore})
      : _auth = auth ?? FirebaseService.auth,
        _firestore = firestore ?? FirebaseService.firestore;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  Stream<User?> authStateChanges() => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  Future<void> signIn(String email, String password) async {
    await _auth.signInWithEmailAndPassword(email: email, password: password);
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw Exception('Sign in failed');

    final adminDoc = await _firestore
        .collection(AppConstants.adminsCollection)
        .doc(uid)
        .get();
    if (!adminDoc.exists) {
      await _auth.signOut();
      throw Exception('Unauthorized: not an admin account');
    }
  }

  Future<void> signOut() => _auth.signOut();

  Future<bool> isAdmin(String uid) async {
    final doc = await _firestore
        .collection(AppConstants.adminsCollection)
        .doc(uid)
        .get();
    return doc.exists;
  }

  Future<void> ensureAdminDocument({
    required String uid,
    required String email,
  }) async {
    await _firestore.collection(AppConstants.adminsCollection).doc(uid).set({
      FirestoreFields.email: email,
      FirestoreFields.role: 'admin',
    });
  }
}
