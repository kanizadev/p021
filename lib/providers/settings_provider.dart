import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('Initialize in main()');
});

const _darkModeKey = 'dark_mode';

final darkModeProvider =
    StateNotifierProvider<DarkModeNotifier, bool>((ref) {
  return DarkModeNotifier(ref.watch(sharedPreferencesProvider));
});

class DarkModeNotifier extends StateNotifier<bool> {
  DarkModeNotifier(this._prefs) : super(_prefs.getBool(_darkModeKey) ?? true);
  final SharedPreferences _prefs;

  Future<void> toggle() async {
    state = !state;
    await _prefs.setBool(_darkModeKey, state);
  }
}
