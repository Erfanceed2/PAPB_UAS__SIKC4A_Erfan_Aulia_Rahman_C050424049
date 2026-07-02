import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/report_card.dart';
import '../../../core/widgets/skeleton_loader.dart';
import '../../auth/providers/auth_provider.dart';
import '../../report/domain/report_model.dart';
import '../providers/toilet_provider.dart';

class ToiletDetailScreen extends ConsumerStatefulWidget {
  final int id;

  const ToiletDetailScreen({super.key, required this.id});

  @override
  ConsumerState<ToiletDetailScreen> createState() => _ToiletDetailScreenState();
}

class _ToiletDetailScreenState extends ConsumerState<ToiletDetailScreen> {
  bool _isConditionUpdating = false;

  void _handleDeleteToilet() {
    showDialog(
      context: context,
      builder: (context) => ConfirmDialog(
        title: 'Hapus Toilet',
        message: 'Apakah Anda yakin ingin menghapus data toilet ini secara permanen?',
        confirmText: 'Hapus',
        isDanger: true,
        onConfirm: () async {
          try {
            await ref.read(toiletRepositoryProvider).deleteToilet(widget.id);
            ref.read(toiletListProvider.notifier).fetchToilets();
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Toilet berhasil dihapus!'), backgroundColor: AppColors.success),
              );
              context.pop();
            }
          } catch (e) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Gagal menghapus toilet: $e'), backgroundColor: AppColors.danger),
              );
            }
          }
        },
      ),
    );
  }

  void _updateCondition(String newCondition) async {
    setState(() {
      _isConditionUpdating = true;
    });

    try {
      await ref.read(toiletRepositoryProvider).updateCondition(widget.id, condition: newCondition);
      ref.invalidate(toiletDetailProvider(widget.id));
      ref.read(toiletListProvider.notifier).fetchToilets();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Kondisi toilet diperbarui menjadi $newCondition'), backgroundColor: AppColors.success),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memperbarui kondisi: $e'), backgroundColor: AppColors.danger),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isConditionUpdating = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final detailAsync = ref.watch(toiletDetailProvider(widget.id));
    final reportsAsync = ref.watch(toiletReportsProvider(widget.id));
    final user = ref.watch(authProvider).user;

    final isAdmin = user?.role.toLowerCase() == 'admin';
    final isStaff = user?.role.toLowerCase() == 'petugas' || isAdmin;
    final isUser = user?.role.toLowerCase() == 'mahasiswa' || user?.role.toLowerCase() == 'dosen';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Toilet'),
        actions: isAdmin
            ? [
                IconButton(
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => context.push('/toilets/${widget.id}/edit'),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: AppColors.danger),
                  onPressed: _handleDeleteToilet,
                ),
              ]
            : null,
      ),
      body: detailAsync.when(
        data: (toilet) {
          // Construct avatar image url
          final imageUrl = (toilet.photo != null && toilet.photo!.isNotEmpty)
              ? (toilet.photo!.startsWith('http')
                  ? toilet.photo!
                  : '${ApiConstants.baseUrl.replaceAll('/api/v1', '')}/storage/${toilet.photo}')
              : null;

          Color condColor;
          String condLabel;
          switch (toilet.condition.toLowerCase()) {
            case 'rusak_ringan':
              condColor = AppColors.warning;
              condLabel = 'Rusak Ringan';
              break;
            case 'rusak_berat':
              condColor = AppColors.danger;
              condLabel = 'Rusak Berat';
              break;
            case 'baik':
            default:
              condColor = AppColors.success;
              condLabel = 'Baik';
              break;
          }

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(toiletDetailProvider(widget.id));
              ref.invalidate(toiletReportsProvider(widget.id));
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Photo Banner
                  if (imageUrl != null)
                    CachedNetworkImage(
                      imageUrl: imageUrl,
                      width: double.infinity,
                      height: 220,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => const SkeletonLoader(height: 220),
                      errorWidget: (context, url, err) => Container(
                        height: 220,
                        color: Colors.grey[200],
                        child: const Icon(Icons.broken_image, size: 50, color: Colors.grey),
                      ),
                    )
                  else
                    Container(
                      height: 160,
                      width: double.infinity,
                      color: AppColors.primaryLight.withOpacity(0.3),
                      child: const Icon(Icons.wc, size: 64, color: AppColors.primary),
                    ),

                  Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Title Section
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                toilet.name,
                                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                              decoration: BoxDecoration(
                                color: condColor.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                condLabel,
                                style: TextStyle(color: condColor, fontWeight: FontWeight.bold, fontSize: 13),
                              ),
                            )
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${toilet.building}, Lantai ${toilet.floor} ${toilet.toiletNumber != null ? '(No. ${toilet.toiletNumber})' : ''}',
                          style: const TextStyle(fontSize: 15, color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 12),
                        
                        if (toilet.description != null && toilet.description!.isNotEmpty) ...[
                          const Text(
                            'Deskripsi',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            toilet.description!,
                            style: const TextStyle(color: AppColors.textSecondary, height: 1.4),
                          ),
                          const SizedBox(height: 20),
                        ],

                        // Quick action report for regular users
                        if (isUser) ...[
                          AppButton(
                            text: 'Laporkan Kerusakan Toilet Ini',
                            onPressed: () => context.push('/reports/create?toilet_id=${toilet.id}'),
                            icon: Icons.add_alert_outlined,
                          ),
                          const SizedBox(height: 20),
                        ],

                        // Quick condition update for Staff / Admin
                        if (isStaff) ...[
                          const Text(
                            'Perbarui Kondisi Toilet (Staff)',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                          const SizedBox(height: 10),
                          _isConditionUpdating
                              ? const Center(child: CircularProgressIndicator())
                              : Row(
                                  children: [
                                    _buildConditionOption('baik', 'Baik', AppColors.success, toilet.condition),
                                    const SizedBox(width: 8),
                                    _buildConditionOption('rusak_ringan', 'Rusak Ringan', AppColors.warning, toilet.condition),
                                    const SizedBox(width: 8),
                                    _buildConditionOption('rusak_berat', 'Rusak Berat', AppColors.danger, toilet.condition),
                                  ],
                                ),
                          const SizedBox(height: 24),
                        ],

                        // Historical Reports Section
                        const Text(
                          'Riwayat Laporan Kerusakan',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        const SizedBox(height: 12),

                        reportsAsync.when(
                          data: (reports) => reports.isEmpty
                              ? Card(
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    side: const BorderSide(color: AppColors.border),
                                  ),
                                  child: const Padding(
                                    padding: EdgeInsets.all(24),
                                    child: Center(
                                      child: Text(
                                        'Tidak ada laporan kerusakan aktif untuk toilet ini.',
                                        style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                  ),
                                )
                              : Column(
                                  children: reports.map((r) {
                                    if (r is Report) {
                                      return ReportCard(report: r);
                                    }
                                    return const SizedBox.shrink();
                                  }).toList(),
                                ),
                          loading: () => const SkeletonLoader(height: 100, borderRadius: 12),
                          error: (err, _) => Text('Gagal memuat riwayat laporan: $err'),
                        ),
                      ],
                    ),
                  )
                ],
              ),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Gagal mengambil detail toilet: $err')),
      ),
    );
  }

  Widget _buildConditionOption(String value, String label, Color color, String currentVal) {
    final isSelected = currentVal.toLowerCase() == value;

    return Expanded(
      child: InkWell(
        onTap: isSelected ? null : () => _updateCondition(value),
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? color : Colors.transparent,
            border: Border.all(color: color, width: 1.5),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : color,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
