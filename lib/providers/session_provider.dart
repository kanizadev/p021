import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:p021/models/session_model.dart';
import 'package:p021/providers/repository_providers.dart';

final activeSessionProvider = StreamProvider<SessionModel?>((ref) {
  return ref.watch(sessionRepositoryProvider).watchActiveSession();
});

final allSessionsProvider = StreamProvider<List<SessionModel>>((ref) {
  return ref.watch(sessionRepositoryProvider).watchAllSessions();
});

final sessionControllerProvider =
    StateNotifierProvider<SessionController, AsyncValue<void>>((ref) {
  return SessionController(ref);
});

class SessionController extends StateNotifier<AsyncValue<void>> {
  SessionController(this._ref) : super(const AsyncData(null));
  final Ref _ref;

  Future<SessionModel?> ensureDefault() async {
    return _ref.read(sessionRepositoryProvider).getOrCreateDefaultSession();
  }

  Future<void> createAndActivate(String title) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final repo = _ref.read(sessionRepositoryProvider);
      final session = await repo.createSession(title);
      await repo.activateSession(session.id);
    });
  }

  Future<void> activate(String sessionId) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await _ref.read(sessionRepositoryProvider).activateSession(sessionId);
    });
  }
}
