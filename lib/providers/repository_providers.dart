import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:p021/repositories/attendance_repository.dart';
import 'package:p021/repositories/auth_repository.dart';
import 'package:p021/repositories/export_repository.dart';
import 'package:p021/repositories/session_repository.dart';
import 'package:p021/repositories/storage_repository.dart';
import 'package:p021/core/services/id_card_service.dart';
import 'package:p021/repositories/user_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository();
});

final userRepositoryProvider = Provider<UserRepository>((ref) {
  return UserRepository();
});

final attendanceRepositoryProvider = Provider<AttendanceRepository>((ref) {
  return AttendanceRepository(
    userRepository: ref.watch(userRepositoryProvider),
  );
});

final sessionRepositoryProvider = Provider<SessionRepository>((ref) {
  return SessionRepository();
});

final storageRepositoryProvider = Provider<StorageRepository>((ref) {
  return StorageRepository();
});

final exportRepositoryProvider = Provider<ExportRepository>((ref) {
  return ExportRepository(
    attendanceRepository: ref.watch(attendanceRepositoryProvider),
  );
});

final idCardServiceProvider = Provider<IdCardService>((ref) {
  return IdCardService(
    userRepository: ref.watch(userRepositoryProvider),
    storageRepository: ref.watch(storageRepositoryProvider),
  );
});
