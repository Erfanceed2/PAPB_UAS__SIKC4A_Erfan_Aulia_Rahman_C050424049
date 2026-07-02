import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/api_constants.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/skeleton_loader.dart';
import '../../auth/providers/auth_provider.dart';
import '../../report/providers/report_provider.dart';

class RekapitulasiScreen extends ConsumerStatefulWidget {
  const RekapitulasiScreen({super.key});

  @override
  ConsumerState<RekapitulasiScreen> createState() => _RekapitulasiScreenState();
}

class _RekapitulasiScreenState extends ConsumerState<RekapitulasiScreen> {
  bool _isExporting = false;

  void _handleExportCSV() async {
    setState(() {
      _isExporting = true;
    });

    try {
      final client = ref.read(dioClientProvider);
      await client.get(ApiConstants.exportReports);

      // Show success modal containing partial content preview
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: const Text('Export CSV Berhasil', style: TextStyle(fontWeight: FontWeight.bold)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Data rekapitulasi pelaporan berhasil diekspor dari database.', style: TextStyle(height: 1.4)),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey[300]!),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.file_present_outlined, color: AppColors.success, size: 28),
                      SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('toilet_reports.csv', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                          Text('Format: UTF-8 CSV', style: TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                        ],
                      )
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
                child: const Text('Tutup'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal mengekspor data: $e'), backgroundColor: AppColors.danger),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isExporting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final reportsState = ref.watch(reportListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rekapitulasi Data'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Export Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Unduh Laporan CSV',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Unduh semua riwayat pelaporan kerusakan toilet untuk kebutuhan audit internal dan arsip.',
                      style: TextStyle(color: AppColors.textSecondary, fontSize: 13, height: 1.4),
                    ),
                    const SizedBox(height: 16),
                    AppButton(
                      text: 'Ekspor ke CSV',
                      onPressed: _handleExportCSV,
                      isLoading: _isExporting,
                      icon: Icons.download_rounded,
                    )
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Previews Table Header
            const Text(
              'Pratinjau Data Terbaru',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 12),

            // Table ListView
            Expanded(
              child: reportsState.isLoading
                  ? const SkeletonLoader(height: 200, borderRadius: 12)
                  : Card(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: SingleChildScrollView(
                            child: DataTable(
                              headingRowColor: WidgetStateProperty.all(AppColors.primary.withOpacity(0.06)),
                              columns: const [
                                DataColumn(label: Text('Kode', style: TextStyle(fontWeight: FontWeight.bold))),
                                DataColumn(label: Text('Toilet', style: TextStyle(fontWeight: FontWeight.bold))),
                                DataColumn(label: Text('Prioritas', style: TextStyle(fontWeight: FontWeight.bold))),
                                DataColumn(label: Text('Status', style: TextStyle(fontWeight: FontWeight.bold))),
                                DataColumn(label: Text('Tanggal', style: TextStyle(fontWeight: FontWeight.bold))),
                              ],
                              rows: reportsState.reports.map((report) {
                                final dateStr = DateFormat('dd/MM/yy').format(report.createdAt);
                                return DataRow(
                                  cells: [
                                    DataCell(Text(report.reportCode, style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary))),
                                    DataCell(Text(report.toilet.name)),
                                    DataCell(Text(report.priority.toUpperCase())),
                                    DataCell(Text(report.status.toUpperCase())),
                                    DataCell(Text(dateStr)),
                                  ],
                                );
                              }).toList(),
                            ),
                          ),
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
