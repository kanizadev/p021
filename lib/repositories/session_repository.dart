import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:p021/core/constants/app_constants.dart';
import 'package:p021/core/constants/firestore_fields.dart';
import 'package:p021/core/services/firebase_service.dart';
import 'package:p021/models/session_model.dart';

class SessionRepository {
  SessionRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseService.firestore;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _sessions =>
      _firestore.collection(AppConstants.sessionsCollection);

  Stream<SessionModel?> watchActiveSession() {
    return _sessions
        .where(FirestoreFields.active, isEqualTo: true)
        .limit(1)
        .snapshots()
        .map((snap) {
      if (snap.docs.isEmpty) return null;
      return SessionModel.fromFirestore(snap.docs.first);
    });
  }

  Stream<List<SessionModel>> watchAllSessions() {
    return _sessions
        .orderBy(FirestoreFields.createdAt, descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(SessionModel.fromFirestore).toList());
  }

  Future<SessionModel> createSession(String title) async {
    final doc = _sessions.doc();
    final session = SessionModel(
      id: doc.id,
      title: title,
      active: false,
      createdAt: DateTime.now(),
    );
    await doc.set(session.toFirestore());
    return session;
  }

  Future<void> activateSession(String sessionId) async {
    final batch = _firestore.batch();
    final activeSnap = await _sessions
        .where(FirestoreFields.active, isEqualTo: true)
        .get();

    for (final doc in activeSnap.docs) {
      batch.update(doc.reference, {FirestoreFields.active: false});
    }
    batch.update(_sessions.doc(sessionId), {FirestoreFields.active: true});
    await batch.commit();
  }

  Future<SessionModel?> getOrCreateDefaultSession() async {
    final active = await _sessions
        .where(FirestoreFields.active, isEqualTo: true)
        .limit(1)
        .get();

    if (active.docs.isNotEmpty) {
      return SessionModel.fromFirestore(active.docs.first);
    }

    final all = await _sessions.limit(1).get();
    if (all.docs.isNotEmpty) {
      final session = SessionModel.fromFirestore(all.docs.first);
      await activateSession(session.id);
      return session;
    }

    final created = await createSession('Default Session');
    await activateSession(created.id);
    return SessionModel(
      id: created.id,
      title: created.title,
      active: true,
      createdAt: created.createdAt,
    );
  }
}
