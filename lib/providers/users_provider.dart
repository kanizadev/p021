import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:p021/models/user_model.dart';
import 'package:p021/providers/repository_providers.dart';

final userSearchQueryProvider = StateProvider<String>((ref) => '');

final usersStreamProvider = StreamProvider<List<UserModel>>((ref) {
  final query = ref.watch(userSearchQueryProvider);
  return ref.watch(userRepositoryProvider).watchUsers(searchQuery: query);
});

final userCountProvider = FutureProvider<int>((ref) async {
  return ref.watch(userRepositoryProvider).getUserCount();
});
