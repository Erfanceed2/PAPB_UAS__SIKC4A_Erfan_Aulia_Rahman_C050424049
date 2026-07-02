import 'package:flutter/material.dart';
import '../../../core/widgets/selected_image_widget.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/loading_overlay.dart';
import '../../dashboard/providers/dashboard_provider.dart';
import '../providers/report_provider.dart';

class UpdateStatusScreen extends ConsumerStatefulWidget {
  final int id;

  const UpdateStatusScreen({super.key, required this.id});

  @override
  ConsumerState<UpdateStatusScreen> createState() => _UpdateStatusScreenState();
}

class _UpdateStatusScreenState extends ConsumerState<UpdateStatusScreen> {
  final _formKey = GlobalKey<FormState>();
  final _notesController = TextEditingController();
  XFile? _selectedPhoto;
  bool _isSaving = false;

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(imageQuality: 70, maxWidth: 600, source: ImageSource.camera);
    if (pickedFile != null) {
      setState(() {
        _selectedPhoto = pickedFile;
      });
    }
  }

  void _handleSubmit() async {
    if (_formKey.currentState!.validate()) {
      if (_selectedPhoto == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Foto bukti perbaikan wajib dilampirkan!'),
            backgroundColor: AppColors.danger,
          ),
        );
        return;
      }

      setState(() {
        _isSaving = true;
      });

      try {
        final repo = ref.read(reportRepositoryProvider);
        await repo.updateReportStatus(
          widget.id,
          status: 'selesai',
          handlerNotes: _notesController.text.trim(),
          photo: _selectedPhoto,
        );

        ref.invalidate(reportDetailProvider(widget.id));
        ref.read(reportListProvider.notifier).fetchReports();
        ref.invalidate(dashboardStatsProvider);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Laporan ditandai selesai! Terima kasih atas kerjanya.'), backgroundColor: AppColors.success),
          );
          context.pop();
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Gagal menyelesaikan perbaikan: $e'), backgroundColor: AppColors.danger),
          );
        }
      } finally {
        if (mounted) {
          setState(() {
            _isSaving = false;
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return LoadingOverlay(
      isLoading: _isSaving,
      message: 'Menyelesaikan laporan perbaikan...',
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Tandai Perbaikan Selesai'),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 12),
                const Text(
                  'Catatan Penanganan',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 8),
                AppTextField(
                  controller: _notesController,
                  labelText: 'Deskripsi Tindakan',
                  hintText: 'Jelaskan tindakan perbaikan yang telah dilakukan...',
                  prefixIcon: Icons.handyman_outlined,
                  maxLines: 4,
                  validator: (v) => Validators.required(v, fieldName: 'Catatan tindakan perbaikan'),
                  readOnly: _isSaving,
                ),
                const SizedBox(height: 24),

                // Proof Photo Upload
                const Text(
                  'Foto Bukti Hasil Perbaikan (Wajib)',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Ambil foto hasil perbaikan toilet di lokasi sebagai bukti penanganan.',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                ),
                const SizedBox(height: 12),

                GestureDetector(
                  onTap: _isSaving ? null : _pickPhoto,
                  child: Container(
                    height: 180,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: AppColors.border),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: _selectedPhoto != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: SelectedImageWidget(file: _selectedPhoto!, fit: BoxFit.cover, width: double.infinity),
                          )
                        : const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.camera_alt_outlined, size: 44, color: AppColors.primary),
                              SizedBox(height: 8),
                              Text('Ambil Foto Bukti Menggunakan Kamera', style: TextStyle(color: AppColors.primary, fontSize: 13, fontWeight: FontWeight.bold)),
                            ],
                          ),
                  ),
                ),
                const SizedBox(height: 36),

                AppButton(
                  text: 'Simpan & Selesaikan',
                  onPressed: _handleSubmit,
                  isLoading: _isSaving,
                  icon: Icons.check,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
