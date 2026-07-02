import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/widgets/main_shell.dart';
import '../features/auth/providers/auth_provider.dart';
import '../features/auth/presentation/splash_screen.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/auth/presentation/register_screen.dart';
import '../features/auth/presentation/forgot_password_screen.dart';
import '../features/auth/presentation/profile_screen.dart';
import '../features/auth/presentation/edit_profile_screen.dart';
import '../features/auth/presentation/change_password_screen.dart';

import '../features/dashboard/presentation/admin_dashboard.dart';
import '../features/dashboard/presentation/petugas_dashboard.dart';
import '../features/dashboard/presentation/user_dashboard.dart';

import '../features/toilet/presentation/toilet_list_screen.dart';
import '../features/toilet/presentation/toilet_detail_screen.dart';
import '../features/toilet/presentation/add_toilet_screen.dart';
import '../features/toilet/presentation/edit_toilet_screen.dart';

import '../features/report/presentation/report_list_screen.dart';
import '../features/report/presentation/create_report_screen.dart';
import '../features/report/presentation/report_detail_screen.dart';
import '../features/report/presentation/update_status_screen.dart';

import '../features/admin/presentation/user_management_screen.dart';
import '../features/admin/presentation/add_user_screen.dart';
import '../features/admin/presentation/edit_user_screen.dart';
import '../features/admin/presentation/category_management_screen.dart';
import '../features/admin/presentation/statistics_screen.dart';
import '../features/admin/presentation/rekapitulasi_screen.dart';

import '../features/notification/presentation/notification_screen.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();
final shellNavigatorKey = GlobalKey<NavigatorState>();

final appRouterStateProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/splash',
    redirect: (context, state) {
      final status = authState.status;
      final location = state.uri.path;

      // Allow splash to load
      if (status == AuthStatus.initial) {
        return '/splash';
      }

      final isLoggingIn = location == '/login' || location == '/register' || location == '/forgot-password';

      if (status == AuthStatus.unauthenticated) {
        // Redirect to login if trying to access protected route
        return isLoggingIn ? null : '/login';
      }

      if (status == AuthStatus.authenticated) {
        // Redirect to dashboard if logged in and trying to go to login/register/splash
        if (isLoggingIn || location == '/splash') {
          return '/dashboard';
        }
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/forgot-password',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      ShellRoute(
        navigatorKey: shellNavigatorKey,
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          GoRoute(
            path: '/dashboard',
            builder: (context, state) => const DashboardResolver(),
          ),
          GoRoute(
            path: '/toilets',
            builder: (context, state) => const ToiletListScreen(),
            routes: [
              GoRoute(
                path: 'add',
                parentNavigatorKey: rootNavigatorKey,
                builder: (context, state) => const AddToiletScreen(),
              ),
              GoRoute(
                path: ':id',
                builder: (context, state) {
                  final id = int.parse(state.pathParameters['id']!);
                  return ToiletDetailScreen(id: id);
                },
                routes: [
                  GoRoute(
                    path: 'edit',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) {
                      final id = int.parse(state.pathParameters['id']!);
                      return EditToiletScreen(id: id);
                    },
                  ),
                ],
              ),
            ],
          ),
          GoRoute(
            path: '/reports',
            builder: (context, state) => const ReportListScreen(),
            routes: [
              GoRoute(
                path: 'create',
                parentNavigatorKey: rootNavigatorKey,
                builder: (context, state) => const CreateReportScreen(),
              ),
              GoRoute(
                path: ':id',
                builder: (context, state) {
                  final id = int.parse(state.pathParameters['id']!);
                  return ReportDetailScreen(id: id);
                },
                routes: [
                  GoRoute(
                    path: 'update-status',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) {
                      final id = int.parse(state.pathParameters['id']!);
                      return UpdateStatusScreen(id: id);
                    },
                  ),
                ],
              ),
            ],
          ),
          GoRoute(
            path: '/notifications',
            builder: (context, state) => const NotificationScreen(),
          ),
          GoRoute(
            path: '/profile',
            builder: (context, state) => const ProfileScreen(),
            routes: [
              GoRoute(
                path: 'edit',
                parentNavigatorKey: rootNavigatorKey,
                builder: (context, state) => const EditProfileScreen(),
              ),
              GoRoute(
                path: 'change-password',
                parentNavigatorKey: rootNavigatorKey,
                builder: (context, state) => const ChangePasswordScreen(),
              ),
            ],
          ),
          // Admin specific screens
          GoRoute(
            path: '/admin/users',
            builder: (context, state) => const UserManagementScreen(),
            routes: [
              GoRoute(
                path: 'add',
                parentNavigatorKey: rootNavigatorKey,
                builder: (context, state) => const AddUserScreen(),
              ),
              GoRoute(
                path: ':id/edit',
                parentNavigatorKey: rootNavigatorKey,
                builder: (context, state) {
                  final id = int.parse(state.pathParameters['id']!);
                  return EditUserScreen(id: id);
                },
              ),
            ],
          ),
          GoRoute(
            path: '/admin/categories',
            builder: (context, state) => const CategoryManagementScreen(),
          ),
          GoRoute(
            path: '/admin/statistics',
            builder: (context, state) => const StatisticsScreen(),
          ),
          GoRoute(
            path: '/admin/rekapitulasi',
            builder: (context, state) => const RekapitulasiScreen(),
          ),
        ],
      ),
    ],
  );
});

class DashboardResolver extends ConsumerWidget {
  const DashboardResolver({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final user = authState.user;

    if (user == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    switch (user.role.toLowerCase()) {
      case 'admin':
        return const AdminDashboardScreen();
      case 'petugas':
        return const PetugasDashboardScreen();
      case 'mahasiswa':
      case 'dosen':
      default:
        return const UserDashboardScreen();
    }
  }
}
