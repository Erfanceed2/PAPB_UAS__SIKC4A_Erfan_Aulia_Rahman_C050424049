import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/report_card.dart';
import '../../../core/widgets/skeleton_loader.dart';
import '../../../core/widgets/dashboard_app_bar.dart';
import '../../auth/providers/auth_provider.dart';
import '../../report/providers/report_provider.dart';
import '../providers/dashboard_provider.dart';
import '../../notification/providers/notification_provider.dart';

class PetugasDashboardScreen extends ConsumerStatefulWidget {
  const PetugasDashboardScreen({super.key});

  @override
  ConsumerState<PetugasDashboardScreen> createState() => _PetugasDashboardScreenState();
}

class _PetugasDashboardScreenState extends ConsumerState<PetugasDashboardScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(notificationProvider.notifier).fetchNotifications());
  }

  @override
  Widget build(BuildContext context) {
    final statsAsync = ref.watch(dashboardStatsProvider);
    final reportsState = ref.watch(reportListProvider);
    final activeUser = ref.watch(authProvider).user;

    // Filter reports for Officer
    // My assignments (status is diproses and handled by current user)
    final myTasks = reportsState.reports.where((r) => 
      r.status.toLowerCase() == 'diproses' && r.handledBy?.id == activeUser?.id
    ).toList();

    // New unassigned issues (status is pending)
    final newIssues = reportsState.reports.where((r) => 
      r.status.toLowerCase() == 'pending'
    ).toList();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: DashboardAppBar(
          roleText: 'Petugas',
          roleColor: AppColors.secondary,
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Tugas Saya', icon: Icon(Icons.handyman_outlined)),
              Tab(text: 'Laporan Baru', icon: Icon(Icons.assignment_late_outlined)),
            ],
            indicatorColor: AppColors.primary,
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.textSecondary,
          ),
        ),
        body: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(dashboardStatsProvider);
            ref.read(reportListProvider.notifier).fetchReports();
          },
          child: Column(
            children: [
              // Top Stats Section
              statsAsync.when(
                data: (data) => Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildStatTile(
                          'Tugas Saya',
                          data['my_pending_reports']?.toString() ?? '0',
                          AppColors.statusProcessing,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildStatTile(
                          'Belum Ditangani',
                          data['unassigned_pending_reports']?.toString() ?? '0',
                          AppColors.statusPending,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildStatTile(
                          'Selesai',
                          data['my_completed_reports']?.toString() ?? '0',
                          AppColors.statusCompleted,
                        ),
                      ),
                    ],
                  ),
                ),
                loading: () => const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: SkeletonLoader(height: 60, borderRadius: 12),
                ),
                error: (err, _) => const SizedBox.shrink(),
              ),

              // Tab Bar View
              Expanded(
                child: TabBarView(
                  children: [
                    // Tab 1: My Tasks (processed status)
                    reportsState.isLoading
                        ? _buildListLoading()
                        : myTasks.isEmpty
                            ? _buildEmptyTasksState(
                                context,
                                'Tidak ada tugas aktif',
                                'Anda tidak memiliki tugas yang sedang dikerjakan saat ini.',
                              )
                            : ListView.builder(
                                padding: const EdgeInsets.all(16),
                                itemCount: myTasks.length,
                                itemBuilder: (context, idx) => ReportCard(report: myTasks[idx]),
                              ),

                    // Tab 2: New unassigned issues
                    reportsState.isLoading
                        ? _buildListLoading()
                        : newIssues.isEmpty
                            ? _buildEmptyTasksState(
                                context,
                                'Semua aman!',
                                'Tidak ada laporan kerusakan yang berstatus menunggu.',
                              )
                            : ListView.builder(
                                padding: const EdgeInsets.all(16),
                                itemCount: newIssues.length,
                                itemBuilder: (context, idx) => ReportCard(report: newIssues[idx]),
                              ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatTile(String label, String value, Color color) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.15), width: 1),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.04),
            blurRadius: 10,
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
              height: 3,
              child: Container(color: color),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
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
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: color,
                        height: 1,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 11,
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

  Widget _buildListLoading() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 3,
      itemBuilder: (context, idx) => const Padding(
        padding: EdgeInsets.only(bottom: 12.0),
        child: SkeletonLoader(height: 110, borderRadius: 12),
      ),
    );
  }

  Widget _buildEmptyTasksState(BuildContext context, String title, String description) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.06),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_circle_outline, size: 48, color: AppColors.primary),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 6),
            Text(
              description,
              style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
