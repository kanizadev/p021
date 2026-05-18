import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:p021/core/constants/app_constants.dart';
import 'package:p021/models/session_model.dart';
import 'package:p021/providers/auth_provider.dart';
import 'package:p021/providers/session_provider.dart';
import 'package:p021/shared/backgrounds/eco_background.dart';
import 'package:p021/shared/widgets/glass_card.dart';
import 'package:p021/shared/widgets/glass_list_tile.dart';
import 'package:p021/shared/widgets/section_header.dart';
import 'package:p021/theme/colors.dart';
import 'package:p021/theme/typography.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _sessionTitleController = TextEditingController();

  @override
  void dispose() {
    _sessionTitleController.dispose();
    super.dispose();
  }

  Future<void> _createSession() async {
    final title = _sessionTitleController.text.trim();
    if (title.isEmpty) return;
    await ref.read(sessionControllerProvider.notifier).createAndActivate(title);
    _sessionTitleController.clear();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Session created and activated')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final sessions = ref.watch(allSessionsProvider);

    return EcoBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.pop(),
          ),
          title: const Text('Settings'),
        ),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            GlassCard(
              animated: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('About', style: AppTypography.titleLarge(context)),
                  const SizedBox(height: 12),
                  GlassListTile(
                    title: AppConstants.appName,
                    subtitle: AppConstants.tagline,
                    leading: const Icon(
                      Icons.spa_outlined,
                      color: AppColors.sageLight,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            GlassCard(
              animated: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SectionHeader(
                    title: 'Attendance sessions',
                    subtitle: 'Create or switch the active check-in session',
                  ),
                  TextField(
                    controller: _sessionTitleController,
                    decoration: const InputDecoration(
                      labelText: 'New session title',
                      hintText: 'e.g. Morning Shift',
                    ),
                  ),
                  const SizedBox(height: 12),
                  GradientGlassButton(
                    label: 'Create & Activate',
                    icon: Icons.add,
                    onPressed: _createSession,
                  ),
                  const SizedBox(height: 8),
                  sessions.when(
                    data: (list) {
                      if (list.isEmpty) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          child: Text(
                            'No sessions yet',
                            style: AppTypography.bodyMedium(context),
                            textAlign: TextAlign.center,
                          ),
                        );
                      }
                      return Column(
                        children: [
                          const Divider(height: 24),
                          ...list.map((SessionModel s) {
                            return GlassListTile(
                              title: s.title,
                              statusChip: StatusChip(
                                label: s.active ? 'Active' : 'Inactive',
                                active: s.active,
                              ),
                              trailing: s.active
                                  ? null
                                  : TextButton(
                                      onPressed: () => ref
                                          .read(
                                            sessionControllerProvider.notifier,
                                          )
                                          .activate(s.id),
                                      child: const Text('Activate'),
                                    ),
                            );
                          }),
                        ],
                      );
                    },
                    loading: () => const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                    error: (e, _) => Text('$e'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            GradientGlassButton(
              label: 'Sign Out',
              icon: Icons.logout,
              onPressed: () async {
                await ref.read(authControllerProvider.notifier).signOut();
              },
            ),
          ],
        ),
      ),
    );
  }
}
