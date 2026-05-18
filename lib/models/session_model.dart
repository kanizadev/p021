import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:p021/core/constants/firestore_fields.dart';

class SessionModel {
  const SessionModel({
    required this.id,
    required this.title,
    required this.active,
    this.createdAt,
  });

  final String id;
  final String title;
  final bool active;
  final DateTime? createdAt;

  factory SessionModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data()! as Map<String, dynamic>;
    return SessionModel(
      id: doc.id,
      title: data[FirestoreFields.title] as String? ?? '',
      active: data[FirestoreFields.active] as bool? ?? false,
      createdAt: (data[FirestoreFields.createdAt] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      FirestoreFields.title: title,
      FirestoreFields.active: active,
      FirestoreFields.createdAt: createdAt != null
          ? Timestamp.fromDate(createdAt!)
          : FieldValue.serverTimestamp(),
    };
  }
}
