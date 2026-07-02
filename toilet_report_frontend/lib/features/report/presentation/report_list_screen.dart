import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/report_card.dart';
import '../../../core/widgets/skeleton_loader.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/error_state_widget.dart';
import '../../auth/providers/auth_provider.dart';
import '../providers/report_provider.dart';

class ReportListScreen extends ConsumerStatefulWidget {
  const ReportListScreen({super.key});

  @override
  ConsumerState<ReportListScreen> createState() => _ReportListScreenState();
}

class _ReportListScreenState extends ConsumerState<ReportListScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => const ReportFilterSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final reportState = ref.watch(reportListProvider);
    final user = ref.watch(authProvider).user;
    final isUser = user?.role.toLowerCase() == 'mahasiswa' || user?.role.toLowerCase() == 'dosen';

    int activeFilters = 0;
    if (reportState.filter.status != null) activeFilters++;
    if (reportState.filter.priority != null) activeFilters++;

    return Scaffold(
      appBar: AppBar(
        title: Text(isUser ? 'Laporan Saya' : 'Daftar Laporan Kerusakan'),
      ),
      floatingActionButton: isUser
          ? FloatingActionButton(
              onPressed: () => context.push('/reports/create'),
              child: const Icon(Icons.add_alert_outlined),
            )
          : null,
      body: Column(
        children: [
          // Search & Filter Header
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Cari kode laporan, judul...',
                        hintStyle: const TextStyle(color: AppColors.textLight, fontSize: 14),
                        prefixIcon: const Icon(Icons.search, color: AppColors.textSecondary),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(vertical: 12),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear, size: 18),
                                onPressed: () {
                                  _searchController.clear();
                                  ref.read(reportListProvider.notifier).updateSearchQuery('');
                                },
                              )
                            : null,
                      ),
                      onChanged: (val) {
                        setState(() {});
                        ref.read(reportListProvider.notifier).updateSearchQuery(val.trim());
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Stack(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.filter_list_rounded, color: AppColors.primary),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.white,
                        side: const BorderSide(color: AppColors.border),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.all(12),
                      ),
                      onPressed: _showFilterSheet,
                    ),
                    if (activeFilters > 0)
                      Positioned(
                        top: 2,
                        right: 2,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: AppColors.danger,
                            shape: BoxShape.circle,
                          ),
                          constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                          child: Text(
                            activeFilters.toString(),
                            style: const TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      )
                  ],
                ),
              ],
            ),
          ),

          // Active filter tags row
          if (activeFilters > 0)
            Container(
              height: 36,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              margin: const EdgeInsets.only(bottom: 12),
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  ActionChip(
                    label: const Text('Reset'),
                    avatar: const Icon(Icons.refresh, size: 14),
                    onPressed: () {
                      ref.read(reportListProvider.notifier).resetFilters();
                    },
                  ),
                  const SizedBox(width: 8),
                  if (reportState.filter.status != null) ...[
                    Chip(
                      label: Text('Status: ${reportState.filter.status}'),
                      onDeleted: () => ref.read(reportListProvider.notifier).updateFilters(
                            reportState.filter.copyWith(clearStatus: true),
                          ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  if (reportState.filter.priority != null) ...[
                    Chip(
                      label: Text('Prioritas: ${reportState.filter.priority}'),
                      onDeleted: () => ref.read(reportListProvider.notifier).updateFilters(
                            reportState.filter.copyWith(clearPriority: true),
                          ),
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),

          // Reports list content
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => ref.read(reportListProvider.notifier).fetchReports(),
              child: reportState.isLoading
                  ? ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: 4,
                      itemBuilder: (context, idx) => const Padding(
                        padding: EdgeInsets.only(bottom: 12.0),
                        child: SkeletonLoader(height: 110, borderRadius: 12),
                      ),
                    )
                  : reportState.errorMessage != null
                      ? ErrorStateWidget(
                          errorMessage: reportState.errorMessage!,
                          onRetry: () => ref.read(reportListProvider.notifier).fetchReports(),
                        )
                      : reportState.reports.isEmpty
                          ? EmptyStateWidget(
                              icon: Icons.assignment_outlined,
                              title: 'Laporan Tidak Ditemukan',
                              description: isUser 
                                  ? 'Anda belum pernah membuat laporan kerusakan toilet.'
                                  : 'Tidak ada laporan kerusakan toilet yang ditemukan.',
                              actionText: isUser ? 'Buat Laporan Baru' : null,
                              onActionPressed: isUser ? () => context.push('/reports/create') : null,
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              itemCount: reportState.reports.length,
                              itemBuilder: (context, idx) => ReportCard(report: reportState.reports[idx]),
                            ),
            ),
          ),
        ],
      ),
    );
  }
}

class ReportFilterSheet extends ConsumerWidget {
  const ReportFilterSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reportState = ref.watch(reportListProvider);
    final activeFilter = reportState.filter;

    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Filter Laporan',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              TextButton(
                onPressed: () {
                  ref.read(reportListProvider.notifier).resetFilters();
                  Navigator.of(context).pop();
                },
                child: const Text('Reset'),
              )
            ],
          ),
          const SizedBox(height: 16),

          // Status Selection
          const Text('Status Laporan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              {'val': 'pending', 'lbl': 'Menunggu'},
              {'val': 'diproses', 'lbl': 'Diproses'},
              {'val': 'selesai', 'lbl': 'Selesai'},
              {'val': 'ditolak', 'lbl': 'Ditolak'},
            ].map((st) {
              final isSelected = activeFilter.status == st['val'];
              return ChoiceChip(
                label: Text(st['lbl']!),
                selected: isSelected,
                onSelected: (val) {
                  ref.read(reportListProvider.notifier).updateFilters(
                        activeFilter.copyWith(
                          status: val ? st['val'] : null,
                          clearStatus: !val,
                        ),
                      );
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 16),

          // Priority Selection
          const Text('Prioritas', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          const SizedBox(height: 8),
          Row(
            children: ['rendah', 'sedang', 'tinggi'].map((prio) {
              final isSelected = activeFilter.priority == prio;
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: ChoiceChip(
                  label: Text(prio.toUpperCase()),
                  selected: isSelected,
                  onSelected: (val) {
                    ref.read(reportListProvider.notifier).updateFilters(
                          activeFilter.copyWith(
                            priority: val ? prio : null,
                            clearPriority: !val,
                          ),
                        );
                  },
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),

          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: const Text('Terapkan Filter', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
