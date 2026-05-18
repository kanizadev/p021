import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:p021/providers/users_provider.dart';
import 'package:p021/routes/app_routes.dart';
import 'package:p021/shared/backgrounds/eco_background.dart';
import 'package:p021/shared/widgets/glass_card.dart';
import 'package:p021/shared/widgets/loading_skeleton.dart';
import 'package:p021/theme/colors.dart';
import 'package:p021/theme/typography.dart';
import 'package:qr_flutter/qr_flutter.dart';

class UsersScreen extends ConsumerWidget {
  const UsersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usersAsync = ref.watch(usersStreamProvider);
    final searchController = TextEditingController(
      text: ref.read(userSearchQueryProvider),
    );

    return EcoBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.pop(),
          ),
          title: const Text('Users'),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                controller: searchController,
                onChanged: (v) =>
                    ref.read(userSearchQueryProvider.notifier).state = v,
                style: const TextStyle(color: AppColors.textPrimary),
                decoration: const InputDecoration(
                  hintText: 'Search users...',
                  prefixIcon: Icon(Icons.search, color: AppColors.accentGreen),
                ),
              ),
            ),
            Expanded(
              child: usersAsync.when(
                data: (users) {
                  if (users.isEmpty) {
                    return const EmptyState(message: 'No users registered yet');
                  }
                  return RefreshIndicator(
                    onRefresh: () async {
                      ref.invalidate(usersStreamProvider);
                    },
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: users.length,
                      itemBuilder: (context, i) {
                        final user = users[i];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: GlassCard(
                            onTap: () => context.push(
                              '${AppRoutes.idCard}/${user.id}',
                              extra: user,
                            ),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor: AppColors.glass15,
                                  backgroundImage: user.profilePhoto != null
                                      ? NetworkImage(user.profilePhoto!)
                                      : null,
                                  child: user.profilePhoto == null
                                      ? Text(user.fullName[0].toUpperCase())
                                      : null,
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        user.fullName,
                                        style: AppTypography.titleLarge(context),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      Text(
                                        user.positionName,
                                        style: AppTypography.bodyMedium(context),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      Text(
                                        '${user.department} • ${user.workField}',
                                        style: AppTypography.label(context),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                                if (user.qrCodeData != null)
                                  QrImageView(
                                    data: user.qrCodeData!,
                                    size: 48,
                                    backgroundColor: Colors.white,
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
                loading: () => const Padding(
                  padding: EdgeInsets.all(16),
                  child: LoadingSkeleton(),
                ),
                error: (e, _) => EmptyState(
                  message: 'Error: $e',
                  icon: Icons.error_outline,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
