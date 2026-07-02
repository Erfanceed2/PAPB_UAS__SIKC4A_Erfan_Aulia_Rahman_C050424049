import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../core/widgets/skeleton_loader.dart';
import '../../auth/providers/auth_provider.dart';
import '../../dashboard/providers/dashboard_provider.dart';
import '../domain/report_model.dart';
import '../providers/report_provider.dart';

class ReportDetailScreen extends ConsumerStatefulWidget {
  final int id;

  const ReportDetailScreen({super.key, required this.id});

  @override
  ConsumerState<ReportDetailScreen> createState() => _ReportDetailScreenState();
}

class _ReportDetailScreenState extends ConsumerState<ReportDetailScreen> {
  bool _isActionRunning = false;

  void _handleStartProcess() async {
    setState(() {
      _isActionRunning = true;
    });

    try {
      final repo = ref.read(reportRepositoryProvider);
      await repo.updateReportStatus(widget.id, status: 'diproses');
      
      ref.invalidate(reportDetailProvider(widget.id));
      ref.read(reportListProvider.notifier).fetchReports();
      ref.invalidate(dashboardStatsProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Laporan mulai diproses! Anda ditugaskan untuk menangani laporan ini.'), backgroundColor: AppColors.success),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal mengubah status: $e'), backgroundColor: AppColors.danger),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isActionRunning = false;
        });
      }
    }
  }

  void _handleRejectReport() {
    final reasonController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Tolak Laporan', style: TextStyle(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Berikan alasan penolakan laporan ini:', style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
            const SizedBox(height: 12),
            TextField(
              controller: reasonController,
              decoration: const InputDecoration(
                hintText: 'Alasan penolakan...',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Batal', style: TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () async {
              final reason = reasonController.text.trim();
              if (reason.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Alasan penolakan wajib diisi!'), backgroundColor: AppColors.danger),
                );
                return;
              }
              Navigator.of(context).pop();

              setState(() {
                _isActionRunning = true;
              });

              try {
                final repo = ref.read(reportRepositoryProvider);
                await repo.updateReportStatus(widget.id, status: 'ditolak', rejectionReason: reason);

                ref.invalidate(reportDetailProvider(widget.id));
                ref.read(reportListProvider.notifier).fetchReports();
                ref.invalidate(dashboardStatsProvider);

                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Laporan ditolak.'), backgroundColor: AppColors.success),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Gagal menolak laporan: $e'), backgroundColor: AppColors.danger),
                  );
                }
              } finally {
                if (mounted) {
                  setState(() {
                    _isActionRunning = false;
                  });
                }
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger, foregroundColor: Colors.white),
            child: const Text('Tolak'),
          ),
        ],
      ),
    );
  }

  void _handleDeleteReport() {
    showDialog(
      context: context,
      builder: (context) => ConfirmDialog(
        title: 'Hapus Laporan',
        message: 'Apakah Anda yakin ingin menghapus data laporan ini secara permanen dari server?',
        confirmText: 'Hapus',
        isDanger: true,
        onConfirm: () async {
          try {
            await ref.read(reportRepositoryProvider).deleteReport(widget.id);
            ref.read(reportListProvider.notifier).fetchReports();
            ref.invalidate(dashboardStatsProvider);
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Laporan berhasil dihapus!'), backgroundColor: AppColors.success),
              );
              context.pop();
            }
          } catch (e) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Gagal menghapus laporan: $e'), backgroundColor: AppColors.danger),
              );
            }
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final detailAsync = ref.watch(reportDetailProvider(widget.id));
    final user = ref.watch(authProvider).user;

    final isAdmin = user?.role.toLowerCase() == 'admin';
    final isStaff = user?.role.toLowerCase() == 'petugas' || isAdmin;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Laporan'),
        actions: isAdmin
            ? [
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: AppColors.danger),
                  onPressed: _handleDeleteReport,
                )
              ]
            : null,
      ),
      body: detailAsync.when(
        data: (report) {
          final beforePhotos = report.photos.where((p) => p.photoType == 'before').toList();
          final afterPhotos = report.photos.where((p) => p.photoType == 'after').toList();
          
          final formattedDate = DateFormat('dd MMMM yyyy, HH:mm').format(report.createdAt);

          Color priorityColor;
          switch (report.priority.toLowerCase()) {
            case 'tinggi':
              priorityColor = AppColors.danger;
              break;
            case 'sedang':
              priorityColor = AppColors.warning;
              break;
            case 'rendah':
            default:
              priorityColor = Colors.grey;
              break;
          }

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(reportDetailProvider(widget.id));
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Status Header Card
                  Card(
                    elevation: 0,
                    margin: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: const BorderSide(color: AppColors.border),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                report.reportCode,
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.primary),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                formattedDate,
                                style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                              )
                            ],
                          ),
                          StatusBadge(status: report.status),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Report details
                  Text(
                    report.title,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 8),

                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: priorityColor.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: priorityColor.withOpacity(0.2)),
                        ),
                        child: Row(
                          children: [
                            Container(width: 6, height: 6, decoration: BoxDecoration(color: priorityColor, shape: BoxShape.circle)),
                            const SizedBox(width: 6),
                            Text(
                              'Prioritas: ${report.priority.toUpperCase()}',
                              style: TextStyle(color: priorityColor, fontSize: 11, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.primary.withOpacity(0.2)),
                        ),
                        child: Text(
                          report.category.name,
                          style: const TextStyle(color: AppColors.primary, fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 32, color: AppColors.divider),

                  // Toilet Location Detail
                  const Text('Lokasi Toilet', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.textSecondary)),
                  const SizedBox(height: 6),
                  InkWell(
                    onTap: () => context.push('/toilets/${report.toilet.id}'),
                    child: Row(
                      children: [
                        const Icon(Icons.wc, color: AppColors.primary, size: 24),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(report.toilet.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                              Text('${report.toilet.building}, Lantai ${report.toilet.floor}', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right, color: AppColors.textSecondary),
                      ],
                    ),
                  ),
                  const Divider(height: 32, color: AppColors.divider),

                  // Reporter Details
                  const Text('Identitas Pelapor', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.textSecondary)),
                  const SizedBox(height: 6),
                  Text(report.reporter.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  Text('${report.reporter.role.toUpperCase()} ${report.reporter.nimNip != null ? "- ${report.reporter.nimNip}" : ""}', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                  const Divider(height: 32, color: AppColors.divider),

                  // Description
                  const Text('Deskripsi Kerusakan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  const SizedBox(height: 8),
                  Text(
                    report.description,
                    style: const TextStyle(fontSize: 15, color: AppColors.textPrimary, height: 1.4),
                  ),
                  const Divider(height: 32, color: AppColors.divider),

                  // Proof Photos Section
                  const Text('Foto Sebelum Perbaikan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  const SizedBox(height: 10),
                  beforePhotos.isEmpty
                      ? const Text('Tidak ada foto dilampirkan', style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic, fontSize: 13))
                      : _buildPhotoGrid(beforePhotos),
                  const SizedBox(height: 20),

                  if (report.status.toLowerCase() == 'selesai') ...[
                    const Text('Foto Setelah Perbaikan (Bukti)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    const SizedBox(height: 10),
                    afterPhotos.isEmpty
                        ? const Text('Tidak ada bukti foto dilampirkan', style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic, fontSize: 13))
                        : _buildPhotoGrid(afterPhotos),
                    const Divider(height: 32, color: AppColors.divider),
                  ],

                  // Handling info
                  if (report.handledBy != null) ...[
                    const Text('Petugas Penanganan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.textSecondary)),
                    const SizedBox(height: 6),
                    Text(report.handledBy!.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    if (report.handlerNotes != null && report.handlerNotes!.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      const Text('Catatan Perbaikan:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.textSecondary)),
                      const SizedBox(height: 4),
                      Text(report.handlerNotes!, style: const TextStyle(color: AppColors.textPrimary, fontSize: 14, height: 1.4)),
                    ],
                    const Divider(height: 32, color: AppColors.divider),
                  ],

                  if (report.rejectionReason != null && report.rejectionReason!.isNotEmpty) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: AppColors.danger.withOpacity(0.06), borderRadius: BorderRadius.circular(8)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Alasan Penolakan:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.danger)),
                          const SizedBox(height: 4),
                          Text(report.rejectionReason!, style: const TextStyle(color: AppColors.textPrimary, fontSize: 14)),
                        ],
                      ),
                    ),
                    const Divider(height: 32, color: AppColors.divider),
                  ],

                  // Action Buttons for Petugas/Admin
                  if (isStaff && !_isActionRunning) ...[
                    if (report.status.toLowerCase() == 'pending') ...[
                      Row(
                        children: [
                          Expanded(
                            child: AppButton(
                              text: 'Mulai Proses',
                              icon: Icons.play_arrow,
                              onPressed: _handleStartProcess,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: AppButton(
                              text: 'Tolak Laporan',
                              variant: AppButtonVariant.danger,
                              icon: Icons.cancel_outlined,
                              onPressed: _handleRejectReport,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                    ] else if (report.status.toLowerCase() == 'diproses' && (report.handledBy?.id == user?.id || isAdmin)) ...[
                      AppButton(
                        text: 'Tandai Selesai Perbaikan',
                        icon: Icons.check_circle_outline,
                        onPressed: () => context.push('/reports/${report.id}/update-status'),
                      ),
                      const SizedBox(height: 24),
                    ]
                  ],
                ],
              ),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Gagal memuat detail laporan: $err')),
      ),
    );
  }

  Widget _buildPhotoGrid(List<ReportPhoto> photos) {
    return SizedBox(
      height: 110,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: photos.length,
        itemBuilder: (context, idx) {
          final photo = photos[idx];
          final imageUrl = photo.photoPath.startsWith('http')
              ? photo.photoPath
              : '${ApiConstants.baseUrl.replaceAll('/api/v1', '')}/storage/${photo.photoPath}';

          return Container(
            width: 110,
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: CachedNetworkImage(
                imageUrl: imageUrl,
                fit: BoxFit.cover,
                placeholder: (context, url) => const SkeletonLoader(height: 110),
                errorWidget: (context, url, err) => const Icon(Icons.broken_image, color: Colors.grey),
              ),
            ),
          );
        },
      ),
    );
  }
}
