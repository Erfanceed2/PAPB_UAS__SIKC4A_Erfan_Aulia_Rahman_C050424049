import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/report_card.dart';
import '../../../core/widgets/skeleton_loader.dart';
import '../../../core/widgets/dashboard_app_bar.dart';
import '../../auth/providers/auth_provider.dart';
import '../../report/providers/report_provider.dart';
import '../../toilet/providers/toilet_provider.dart';
import '../providers/dashboard_provider.dart';

import '../../notification/providers/notification_provider.dart';

class UserDashboardScreen extends ConsumerStatefulWidget {
  const UserDashboardScreen({super.key});

  @override
  ConsumerState<UserDashboardScreen> createState() => _UserDashboardScreenState();
}

class _UserDashboardScreenState extends ConsumerState<UserDashboardScreen> {
  @override
  void initState() {
    super.initState();
    // Fetch notifications silently on dashboard initialization
    Future.microtask(() => ref.read(notificationProvider.notifier).fetchNotifications());
  }

  @override
  Widget build(BuildContext context) {
    final statsAsync = ref.watch(dashboardStatsProvider);
    final myReportsAsync = ref.watch(myReportsProvider);
    final toiletsState = ref.watch(toiletListProvider);

    // Filter toilets with issues
    final toiletsWithIssues = toiletsState.toilets.where((t) => 
      t.condition.toLowerCase() == 'rusak_ringan' || t.condition.toLowerCase() == 'rusak_berat'
    ).toList();

    final authState = ref.watch(authProvider);
    final user = authState.user;
    final roleName = user?.role ?? 'Mahasiswa';
    final roleText = roleName.toLowerCase() == 'dosen' ? 'Dosen' : 'Mahasiswa';
    final roleColor = roleName.toLowerCase() == 'dosen' ? const Color(0xFF7C3AED) : AppColors.primary;

    return Scaffold(
      appBar: DashboardAppBar(
        roleText: roleText,
        roleColor: roleColor,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(dashboardStatsProvider);
          ref.invalidate(myReportsProvider);
          ref.read(toiletListProvider.notifier).fetchToilets();
          await ref.read(notificationProvider.notifier).fetchNotifications();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Hero Quick Action Banner
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.primary, AppColors.primaryDark],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: const [
                    BoxShadow(color: AppColors.shadow, blurRadius: 8, offset: Offset(0, 4))
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Temukan Toilet Bermasalah?',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Laporkan segera kondisi toilet yang rusak atau tidak bersih demi kenyamanan bersama.',
                      style: TextStyle(fontSize: 13, color: Colors.white.withOpacity(0.85), height: 1.4),
                    ),
                    const SizedBox(height: 18),
                    ElevatedButton.icon(
                      onPressed: () => context.push('/reports/create'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppColors.primary,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        elevation: 0,
                      ),
                      icon: const Icon(Icons.add_circle, size: 18),
                      label: const Text(
                        'Buat Laporan Baru',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Summary stats section
              const Text(
                'Laporan Saya',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 12),
              statsAsync.when(
                data: (data) => Row(
                  children: [
                    Expanded(
                      child: _buildCountCard(
                        'Total Laporan',
                        data['my_total_reports']?.toString() ?? '0',
                        AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildCountCard(
                        'Menunggu',
                        data['my_pending_reports']?.toString() ?? '0',
                        AppColors.statusPending,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildCountCard(
                        'Selesai',
                        data['my_completed_reports']?.toString() ?? '0',
                        AppColors.statusCompleted,
                      ),
                    ),
                  ],
                ),
                loading: () => const SkeletonLoader(height: 70, borderRadius: 12),
                error: (err, _) => const SizedBox.shrink(),
              ),
              const SizedBox(height: 24),

              // Toilet Alert Warnings
              if (toiletsWithIssues.isNotEmpty) ...[
                const Text(
                  'Toilet Dalam Perbaikan / Rusak',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 100,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: toiletsWithIssues.length,
                    itemBuilder: (context, idx) {
                      final toilet = toiletsWithIssues[idx];
                      return Container(
                        width: 200,
                        margin: const EdgeInsets.only(right: 12, bottom: 4),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.danger.withOpacity(0.04),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.danger.withOpacity(0.2)),
                        ),
                        child: InkWell(
                          onTap: () => context.push('/toilets/${toilet.id}'),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.warning, color: AppColors.danger, size: 16),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      toilet.name,
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${toilet.building}, Lt. ${toilet.floor}',
                                style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                toilet.condition == 'rusak_berat' ? 'Rusak Berat' : 'Rusak Ringan',
                                style: const TextStyle(color: AppColors.danger, fontSize: 10, fontWeight: FontWeight.bold),
                              )
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 24),
              ],

              // Latest Report Status
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Riwayat Laporan Terbaru',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                  ),
                  TextButton(
                    onPressed: () => context.go('/reports'),
                    child: const Text('Lihat Semua'),
                  )
                ],
              ),
              const SizedBox(height: 8),
              
              myReportsAsync.when(
                data: (reports) => reports.isEmpty
                    ? const Card(
                        child: Padding(
                          padding: EdgeInsets.all(24),
                          child: Center(
                            child: Text(
                              'Anda belum pernah membuat laporan kerusakan.',
                              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      )
                    : Column(
                        children: reports
                            .take(3)
                            .map((report) => ReportCard(report: report))
                            .toList(),
                      ),
                loading: () => Column(
                  children: List.generate(
                    2,
                    (idx) => const Padding(
                      padding: EdgeInsets.only(bottom: 12.0),
                      child: SkeletonLoader(height: 110, borderRadius: 12),
                    ),
                  ),
                ),
                error: (err, _) => Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text('Gagal mengambil laporan saya: $err'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCountCard(String label, String value, Color color) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.15), width: 1),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 4,
              child: Container(color: color),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.08),
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      value,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: color,
                        height: 1,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
