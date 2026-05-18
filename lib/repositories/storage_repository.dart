import 'dart:typed_data';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:p021/core/constants/app_constants.dart';
import 'package:p021/core/services/firebase_service.dart';

class StorageRepository {
  StorageRepository({FirebaseStorage? storage})
      : _storage = storage ?? FirebaseService.storage;

  final FirebaseStorage _storage;

  Future<String> uploadProfilePhoto(String userId, Uint8List bytes) async {
    final ref = _storage.ref('${AppConstants.profilePhotosPath}/$userId.jpg');
    await ref.putData(bytes, SettableMetadata(contentType: 'image/jpeg'));
    return ref.getDownloadURL();
  }

  Future<String> uploadIdCard(String userId, Uint8List bytes) async {
    final ref = _storage.ref('${AppConstants.idCardsPath}/$userId.png');
    await ref.putData(bytes, SettableMetadata(contentType: 'image/png'));
    return ref.getDownloadURL();
  }
}
