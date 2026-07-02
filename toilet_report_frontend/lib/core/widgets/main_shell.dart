import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/providers/auth_provider.dart';
import '../constants/app_colors.dart';

class MainShell extends ConsumerWidget {
  final Widget child;

  const MainShell({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final user = authState.user;

    if (user == null) {
      return Scaffold(body: child);
    }

    final role = user.role.toLowerCase();

    // Define tabs based on role
    final List<Map<String, dynamic>> tabs = [];

    if (role == 'admin') {
      tabs.addAll([
        {'label': 'Beranda', 'icon': Icons.dashboard_outlined, 'activeIcon': Icons.dashboard, 'path': '/dashboard'},
        {'label': 'Laporan', 'icon': Icons.assignment_outlined, 'activeIcon': Icons.assignment, 'path': '/reports'},
        {'label': 'Toilet', 'icon': Icons.wc_outlined, 'activeIcon': Icons.wc, 'path': '/toilets'},
        {'label': 'Pengguna', 'icon': Icons.people_outline, 'activeIcon': Icons.people, 'path': '/admin/users'},
        {'label': 'Profil', 'icon': Icons.person_outline, 'activeIcon': Icons.person, 'path': '/profile'},
      ]);
    } else if (role == 'petugas') {
      tabs.addAll([
        {'label': 'Beranda', 'icon': Icons.dashboard_outlined, 'activeIcon': Icons.dashboard, 'path': '/dashboard'},
        {'label': 'Laporan', 'icon': Icons.assignment_outlined, 'activeIcon': Icons.assignment, 'path': '/reports'},
        {'label': 'Profil', 'icon': Icons.person_outline, 'activeIcon': Icons.person, 'path': '/profile'},
      ]);
    } else {
      // Mahasiswa & Dosen
      tabs.addAll([
        {'label': 'Beranda', 'icon': Icons.home_outlined, 'activeIcon': Icons.home, 'path': '/dashboard'},
        {'label': 'Toilet', 'icon': Icons.wc_outlined, 'activeIcon': Icons.wc, 'path': '/toilets'},
        {'label': 'Buat Laporan', 'icon': Icons.add_circle_outline, 'activeIcon': Icons.add_circle, 'path': '/reports/create'},
        {'label': 'Laporan Saya', 'icon': Icons.history_outlined, 'activeIcon': Icons.history, 'path': '/reports'},
        {'label': 'Profil', 'icon': Icons.person_outline, 'activeIcon': Icons.person, 'path': '/profile'},
      ]);
    }

    // Determine current index from route path
    final location = GoRouterState.of(context).uri.path;
    int currentIndex = tabs.indexWhere((tab) {
      final path = tab['path'] as String;
      if (path == '/dashboard') {
        return location == '/dashboard' || location == '/';
      }
      return location.startsWith(path);
    });
    if (currentIndex == -1) currentIndex = 0;

    return Scaffold(
      body: child,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: AppColors.shadow,
              blurRadius: 10,
              spreadRadius: 2,
            )
          ]
        ),
        child: BottomNavigationBar(
          currentIndex: currentIndex,
          onTap: (index) {
            context.go(tabs[index]['path'] as String);
          },
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: AppColors.primary,
          unselectedItemColor: AppColors.textSecondary,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
          unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 11),
          elevation: 0,
          items: tabs.map((tab) {
            final icon = tab['icon'] as IconData;
            final activeIcon = tab['activeIcon'] as IconData;
            final label = tab['label'] as String;

            // Optional notification badge on "Notifikasi" if ever added to navigation, 
            // but we can put it on the AppBar.
            return BottomNavigationBarItem(
              icon: Icon(icon),
              activeIcon: Icon(activeIcon),
              label: label,
            );
          }).toList(),
        ),
      ),
    );
  }
}
