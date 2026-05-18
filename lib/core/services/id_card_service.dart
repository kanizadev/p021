import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:p021/models/user_model.dart';
import 'package:p021/repositories/storage_repository.dart';
import 'package:p021/repositories/user_repository.dart';
import 'package:p021/shared/components/id_card_widget.dart';
import 'package:screenshot/screenshot.dart';

/// Renders [IdCardWidget] off-screen and uploads PNG to Firebase Storage.
class IdCardService {
  IdCardService({
    UserRepository? userRepository,
    StorageRepository? storageRepository,
  })  : _userRepository = userRepository ?? UserRepository(),
        _storageRepository = storageRepository ?? StorageRepository();

  final UserRepository _userRepository;
  final StorageRepository _storageRepository;
  final _screenshotController = ScreenshotController();

  Future<UserModel> generateAndUpload(UserModel user) async {
    final bytes = await _capture(user);
    if (bytes == null) return user;

    try {
      final url = await _storageRepository.uploadIdCard(user.id, bytes);
      await _userRepository.updateIdCardUrl(user.id, url);
      return user.copyWith(idCardUrl: url);
    } catch (_) {
      // Storage may not be enabled yet — user still registered.
      return user;
    }
  }

  Future<Uint8List?> _capture(UserModel user) async {
    return _screenshotController.captureFromWidget(
      Material(
        color: Colors.transparent,
        child: MediaQuery(
          data: const MediaQueryData(),
          child: IdCardWidget(user: user),
        ),
      ),
      delay: const Duration(milliseconds: 20),
      pixelRatio: 3,
    );
  }
}
