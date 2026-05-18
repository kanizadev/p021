import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:p021/features/attendance/presentation/attendance_screen.dart';
import 'package:p021/features/auth/presentation/login_screen.dart';
import 'package:p021/features/dashboard/presentation/dashboard_screen.dart';
import 'package:p021/features/export/presentation/export_screen.dart';
import 'package:p021/features/home/presentation/home_screen.dart';
import 'package:p021/features/id_cards/presentation/id_card_screen.dart';
import 'package:p021/features/nfc/presentation/nfc_scan_screen.dart';
import 'package:p021/features/qr/presentation/qr_scan_screen.dart';
import 'package:p021/features/scan/presentation/registration_screen.dart';
import 'package:p021/features/scan/presentation/success_screen.dart';
import 'package:p021/features/settings/presentation/settings_screen.dart';
import 'package:p021/features/splash/presentation/splash_screen.dart';
import 'package:p021/features/users/presentation/users_screen.dart';
import 'package:p021/models/scan_type.dart';
import 'package:p021/models/user_model.dart';
import 'package:p021/providers/auth_provider.dart';
import 'package:p021/providers/repository_providers.dart';
import 'package:p021/routes/app_routes.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: GoRouterRefreshStream(
      ref.read(authRepositoryProvider).authStateChanges(),
    ),
    redirect: (context, state) {
      final isLoading = authState.isLoading;
      final user = authState.valueOrNull;
      final loc = state.matchedLocation;

      if (loc == AppRoutes.splash) return null;
      if (isLoading) return null;

      final isLogin = loc == AppRoutes.login;
      if (user == null && !isLogin) return AppRoutes.login;
      if (user != null && isLogin) return AppRoutes.home;
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (_, __) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (_, __) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.home,
        builder: (_, __) => const HomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.nfcScan,
        builder: (_, __) => const NfcScanScreen(),
      ),
      GoRoute(
        path: AppRoutes.qrScan,
        builder: (_, __) => const QrScanScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>? ?? {};
          return RegistrationScreen(
            nfcUid: extra['nfcUid'] as String?,
            qrId: extra['qrId'] as String?,
            scanType: extra['scanType'] as ScanType? ?? ScanType.nfc,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.success,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>? ?? {};
          return SuccessScreen(
            user: extra['user'] as UserModel,
            timestamp: extra['timestamp'] as DateTime? ?? DateTime.now(),
            scanType: extra['scanType'] as ScanType? ?? ScanType.nfc,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.dashboard,
        builder: (_, __) => const DashboardScreen(),
      ),
      GoRoute(
        path: AppRoutes.users,
        builder: (_, __) => const UsersScreen(),
      ),
      GoRoute(
        path: AppRoutes.attendance,
        builder: (_, __) => const AttendanceScreen(),
      ),
      GoRoute(
        path: AppRoutes.export,
        builder: (_, __) => const ExportScreen(),
      ),
      GoRoute(
        path: '${AppRoutes.idCard}/:userId',
        builder: (context, state) {
          final user = state.extra as UserModel?;
          return IdCardScreen(
            userId: state.pathParameters['userId']!,
            user: user,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (_, __) => const SettingsScreen(),
      ),
    ],
  );
});

class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }
  late final dynamic _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
