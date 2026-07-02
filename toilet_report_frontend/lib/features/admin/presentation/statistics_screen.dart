import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../../core/constants/api_constants.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../auth/providers/auth_provider.dart';
import 'package:intl/intl.dart';

final statsCombinedProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final client = ref.read(dioClientProvider);
  final reportsResponse = await client.get(ApiConstants.statsReports);
  final toiletsResponse = await client.get(ApiConstants.statsToilets);
  final performanceResponse = await client.get(ApiConstants.statsPerformance);
  return {
    'reports': reportsResponse.data['data'] as Map<String, dynamic>,
    'toilets': toiletsResponse.data['data'] as Map<String, dynamic>,
    'performance': performanceResponse.data['data'] as List<dynamic>,
  };
});

class StatisticsScreen extends ConsumerWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(statsCombinedProvider);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Statistik Analitis'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Laporan', icon: Icon(Icons.analytics_outlined)),
              Tab(text: 'Toilet', icon: Icon(Icons.wc_outlined)),
              Tab(text: 'Petugas', icon: Icon(Icons.speed_outlined)),
            ],
            indicatorColor: AppColors.primary,
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.textSecondary,
          ),
        ),
        body: statsAsync.when(
          data: (data) => TabBarView(
            children: [
              _buildReportStatsTab(data['reports']),
              _buildToiletStatsTab(data['toilets']),
              _buildPerformanceTab(data['performance']),
            ],
          ),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, _) => Center(child: Text('Gagal mengambil data statistik: $err')),
        ),
      ),
    );
  }

  Widget _buildReportStatsTab(Map<String, dynamic> data) {
    final status = data['by_status'] as Map<String, dynamic>;
    final pending = double.parse((status['pending'] ?? 0).toString());
    final processing = double.parse((status['diproses'] ?? 0).toString());
    final completed = double.parse((status['selesai'] ?? 0).toString());
    final rejected = double.parse((status['ditolak'] ?? 0).toString());
    final total = pending + processing + completed + rejected;

    final last7Days = data['last_7_days'] as List<dynamic>;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Distribusi Status Laporan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 16),
          if (total == 0)
            const Center(child: Text('Belum ada data laporan masuk'))
          else ...[
            SizedBox(
              height: 180,
              child: PieChart(
                PieChartData(
                  sectionsSpace: 4,
                  centerSpaceRadius: 40,
                  sections: [
                    PieChartSectionData(color: AppColors.statusPending, value: pending, title: '${((pending/total)*100).toStringAsFixed(0)}%', radius: 40, titleStyle: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                    PieChartSectionData(color: AppColors.statusProcessing, value: processing, title: '${((processing/total)*100).toStringAsFixed(0)}%', radius: 40, titleStyle: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                    PieChartSectionData(color: AppColors.statusCompleted, value: completed, title: '${((completed/total)*100).toStringAsFixed(0)}%', radius: 40, titleStyle: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                    PieChartSectionData(color: AppColors.statusRejected, value: rejected, title: '${((rejected/total)*100).toStringAsFixed(0)}%', radius: 40, titleStyle: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildLegendItem('Menunggu', AppColors.statusPending),
                _buildLegendItem('Diproses', AppColors.statusProcessing),
                _buildLegendItem('Selesai', AppColors.statusCompleted),
                _buildLegendItem('Ditolak', AppColors.statusRejected),
              ],
            ),
          ],
          const Divider(height: 40, color: AppColors.divider),

          const Text('Tren Laporan 7 Hari Terakhir', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 20),
          if (last7Days.isEmpty)
            const Center(child: Text('Belum ada data tren mingguan'))
          else
            SizedBox(
              height: 200,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: last7Days.map((item) => double.parse(item['total'].toString())).reduce((a, b) => a > b ? a : b) + 2,
                  barGroups: last7Days.asMap().entries.map((entry) {
                    final idx = entry.key;
                    final totalVal = double.parse(entry.value['total'].toString());
                    return BarChartGroupData(
                      x: idx,
                      barRods: [
                        BarChartRodData(
                          toY: totalVal,
                          color: AppColors.primary,
                          width: 14,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ],
                    );
                  }).toList(),
                  titlesData: FlTitlesData(
                    show: true,
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (val, meta) {
                          final idx = val.toInt();
                          if (idx >= 0 && idx < last7Days.length) {
                            final dateStr = last7Days[idx]['date'].toString();
                            final parsedDate = DateTime.parse(dateStr);
                            return Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Text(DateFormat('dd/MM').format(parsedDate), style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                            );
                          }
                          return const Text('');
                        },
                      ),
                    ),
                    leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  gridData: const FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildToiletStatsTab(Map<String, dynamic> data) {
    final condition = data['by_condition'] as Map<String, dynamic>;
    final baik = double.parse((condition['baik'] ?? 0).toString());
    final rusakRingan = double.parse((condition['rusak_ringan'] ?? 0).toString());
    final rusakBerat = double.parse((condition['rusak_berat'] ?? 0).toString());
    final total = baik + rusakRingan + rusakBerat;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Kondisi Kerusakan Toilet', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 16),
          if (total == 0)
            const Center(child: Text('Belum ada data toilet'))
          else ...[
            SizedBox(
              height: 180,
              child: PieChart(
                PieChartData(
                  sectionsSpace: 4,
                  centerSpaceRadius: 40,
                  sections: [
                    PieChartSectionData(color: AppColors.success, value: baik, title: '${((baik/total)*100).toStringAsFixed(0)}%', radius: 40, titleStyle: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                    PieChartSectionData(color: AppColors.warning, value: rusakRingan, title: '${((rusakRingan/total)*100).toStringAsFixed(0)}%', radius: 40, titleStyle: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                    PieChartSectionData(color: AppColors.danger, value: rusakBerat, title: '${((rusakBerat/total)*100).toStringAsFixed(0)}%', radius: 40, titleStyle: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildLegendItem('Baik', AppColors.success),
                _buildLegendItem('Rusak Ringan', AppColors.warning),
                _buildLegendItem('Rusak Berat', AppColors.danger),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPerformanceTab(List<dynamic> performanceList) {
    return performanceList.isEmpty
        ? const EmptyStateWidget(
            icon: Icons.speed_outlined,
            title: 'Data Kinerja Kosong',
            description: 'Belum ada data performa petugas yang tersimpan.',
          )
        : ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: performanceList.length,
            itemBuilder: (context, idx) {
              final perf = performanceList[idx] as Map<String, dynamic>;
              final count = perf['completed_count'] ?? 0;
              final avgTime = double.tryParse(perf['avg_handling_time_minutes'].toString()) ?? 0.0;

              return Card(
                elevation: 0,
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: AppColors.border)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: AppColors.primary.withOpacity(0.08),
                        child: const Icon(Icons.person, color: AppColors.primary),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(perf['officer_name'].toString(), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                            const SizedBox(height: 4),
                            Text('Menyelesaikan $count laporan', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Text('Rata-rata Respon', style: TextStyle(fontSize: 10, color: AppColors.textLight)),
                          const SizedBox(height: 2),
                          Text(
                            avgTime > 60 
                                ? '${(avgTime / 60).toStringAsFixed(1)} Jam' 
                                : '${avgTime.toStringAsFixed(0)} Menit',
                            style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary, fontSize: 14),
                          )
                        ],
                      )
                    ],
                  ),
                ),
              );
            },
          );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textSecondary),
        ),
      ],
    );
  }
}
