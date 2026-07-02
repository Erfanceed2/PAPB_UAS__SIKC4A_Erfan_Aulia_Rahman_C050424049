import 'package:flutter/material.dart';
import '../../../core/widgets/selected_image_widget.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/loading_overlay.dart';
import '../../../core/widgets/photo_grid_view.dart';
import '../../toilet/domain/toilet_model.dart';
import '../../toilet/providers/toilet_provider.dart';
import '../domain/report_model.dart';
import '../providers/report_provider.dart';
import '../../../core/widgets/skeleton_loader.dart';

class CreateReportScreen extends ConsumerStatefulWidget {
  const CreateReportScreen({super.key});

  @override
  ConsumerState<CreateReportScreen> createState() => _CreateReportScreenState();
}

class _CreateReportScreenState extends ConsumerState<CreateReportScreen> {
  int _currentStep = 0;
  bool _isSubmitting = false;

  // Form selections
  Toilet? _selectedToilet;
  int? _selectedCategoryId;
  String _selectedPriority = 'sedang';
  
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final List<XFile> _selectedPhotos = [];

  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    // Preselect toilet if passed via route query params
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final uri = GoRouterState.of(context).uri;
      final toiletIdParam = uri.queryParameters['toilet_id'];
      if (toiletIdParam != null) {
        final toiletId = int.tryParse(toiletIdParam);
        if (toiletId != null) {
          final toilets = ref.read(toiletListProvider).toilets;
          final match = toilets.where((t) => t.id == toiletId);
          if (match.isNotEmpty) {
            setState(() {
              _selectedToilet = match.first;
              _currentStep = 1; // skip toilet selection
            });
          }
        }
      }
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final picker = ImagePicker();
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Unggah Foto Kerusakan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 12),
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined),
                title: const Text('Ambil dari Kamera'),
                onTap: () => Navigator.of(context).pop(ImageSource.camera),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('Pilih dari Galeri'),
                onTap: () => Navigator.of(context).pop(ImageSource.gallery),
              ),
            ],
          ),
        ),
      ),
    );

    if (source != null) {
      final pickedFile = await picker.pickImage(imageQuality: 70, maxWidth: 600, source: source);
      if (pickedFile != null) {
        setState(() {
          _selectedPhotos.add(pickedFile);
        });
      }
    }
  }

  void _handleSubmit() async {
    setState(() {
      _isSubmitting = true;
    });

    try {
      final repo = ref.read(reportRepositoryProvider);
      final createdReport = await repo.createReport(
        toiletId: _selectedToilet!.id,
        categoryId: _selectedCategoryId!,
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        priority: _selectedPriority,
        photos: _selectedPhotos,
      );

      // Invalidate dashboard and reports feeds
      ref.invalidate(myReportsProvider);
      ref.read(reportListProvider.notifier).fetchReports();

      if (mounted) {
        // Confirmation Screen (Success modal)
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: const Text('Laporan Terkirim', style: TextStyle(fontWeight: FontWeight.bold)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Laporan Anda berhasil diproses oleh sistem.', style: TextStyle(height: 1.4)),
                const SizedBox(height: 12),
                const Text('Kode Laporan:', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                Text(
                  createdReport.reportCode,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: AppColors.primary),
                ),
              ],
            ),
            actions: [
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop(); // pop dialog
                  context.pop(); // pop create screen
                  context.push('/reports/${createdReport.id}'); // navigate to detail
                },
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
                child: const Text('Tampilkan Detail'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal mengirim laporan: $e'), backgroundColor: AppColors.danger),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final toiletsState = ref.watch(toiletListProvider);
    final categoriesAsync = ref.watch(categoriesProvider);

    return LoadingOverlay(
      isLoading: _isSubmitting,
      message: 'Mengirim laporan kerusakan...',
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Buat Laporan Baru'),
        ),
        body: Column(
          children: [
            // Custom Stepper Indicator Header
            Container(
              padding: const EdgeInsets.symmetric(vertical: 16),
              color: Colors.white,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildStepIndicator(0, 'Pilih Toilet', _currentStep == 0),
                  _buildStepDivider(),
                  _buildStepIndicator(1, 'Formulir', _currentStep == 1),
                  _buildStepDivider(),
                  _buildStepIndicator(2, 'Foto', _currentStep == 2),
                  _buildStepDivider(),
                  _buildStepIndicator(3, 'Konfirmasi', _currentStep == 3),
                ],
              ),
            ),
            const Divider(height: 1, color: AppColors.border),

            // Stepper view contents
            Expanded(
              child: _buildStepContent(toiletsState, categoriesAsync),
            ),

            // Navigation Buttons Bottom Bar
            if (_currentStep > 0)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: AppColors.border)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          setState(() {
                            _currentStep--;
                          });
                        },
                        style: OutlinedButton.styleFrom(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: const Text('Kembali'),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          if (_currentStep == 1) {
                            if (_formKey.currentState!.validate() && _selectedCategoryId != null) {
                              setState(() => _currentStep++);
                            } else if (_selectedCategoryId == null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Pilih kategori kerusakan terlebih dahulu!'), backgroundColor: AppColors.danger),
                              );
                            }
                          } else if (_currentStep == 2) {
                            setState(() => _currentStep++);
                          } else if (_currentStep == 3) {
                            _handleSubmit();
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: Text(_currentStep == 3 ? 'Kirim Laporan' : 'Lanjutkan'),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepIndicator(int stepIndex, String title, bool isActive) {
    final completed = _currentStep > stepIndex;
    return Column(
      children: [
        CircleAvatar(
          radius: 12,
          backgroundColor: completed
              ? AppColors.primary
              : (isActive ? AppColors.primary : Colors.grey[200]),
          child: completed
              ? const Icon(Icons.check, size: 14, color: Colors.white)
              : Text(
                  (stepIndex + 1).toString(),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: isActive ? Colors.white : Colors.grey[600],
                  ),
                ),
        ),
        const SizedBox(height: 4),
        Text(
          title,
          style: TextStyle(
            fontSize: 10,
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
            color: isActive ? AppColors.primary : Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildStepDivider() {
    return Container(
      width: 30,
      height: 1.5,
      color: Colors.grey[300],
      margin: const EdgeInsets.only(left: 4, right: 4, bottom: 12),
    );
  }

  Widget _buildStepContent(ToiletListState toiletsState, AsyncValue<List<DamageCategory>> categoriesAsync) {
    switch (_currentStep) {
      case 0: // Step 1: Select Toilet
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Text(
                'Pilih Lokasi Toilet',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Text('Cari dan pilih toilet yang mengalami kerusakan:', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: toiletsState.toilets.length,
                itemBuilder: (context, idx) {
                  final toilet = toiletsState.toilets[idx];
                  return Card(
                    elevation: 0,
                    margin: const EdgeInsets.only(bottom: 8),
                    color: _selectedToilet?.id == toilet.id ? AppColors.primaryLight.withOpacity(0.4) : Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(
                        color: _selectedToilet?.id == toilet.id ? AppColors.primary : AppColors.border,
                        width: 1.5,
                      ),
                    ),
                    child: ListTile(
                      title: Text(toilet.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                      subtitle: Text('${toilet.building}, Lt. ${toilet.floor}', style: const TextStyle(fontSize: 12)),
                      trailing: const Icon(Icons.chevron_right, color: AppColors.primary),
                      onTap: () {
                        setState(() {
                          _selectedToilet = toilet;
                          _currentStep = 1;
                        });
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        );

      case 1: // Step 2: Form Details
        return SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_selectedToilet != null)
                  Card(
                    color: AppColors.primaryLight.withOpacity(0.1),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                      child: Row(
                        children: [
                          const Icon(Icons.location_on, color: AppColors.primary),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Lokasi Toilet Terpilih:', style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                                Text(_selectedToilet!.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                              ],
                            ),
                          ),
                          TextButton(
                            onPressed: () => setState(() => _currentStep = 0),
                            child: const Text('Ganti'),
                          )
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 16),

                AppTextField(
                  controller: _titleController,
                  labelText: 'Judul Laporan',
                  hintText: 'Contoh: Wastafel Bocor, Pintu Lepas',
                  prefixIcon: Icons.title,
                  validator: (v) => Validators.required(v, fieldName: 'Judul laporan'),
                ),
                const SizedBox(height: 16),

                // Category Selection
                const Text('Kategori Kerusakan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 8),
                categoriesAsync.when(
                  data: (categories) => Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border, width: 1.0),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButtonFormField<int>(
                        initialValue: _selectedCategoryId,
                        decoration: const InputDecoration(border: InputBorder.none, hintText: 'Pilih kategori kerusakan'),
                        items: categories.map((cat) {
                          return DropdownMenuItem(value: cat.id, child: Text(cat.name));
                        }).toList(),
                        onChanged: (val) {
                          setState(() {
                            _selectedCategoryId = val;
                          });
                        },
                      ),
                    ),
                  ),
                  loading: () => const SkeletonLoader(height: 50, borderRadius: 12),
                  error: (err, _) => Text('Gagal memuat kategori: $err'),
                ),
                const SizedBox(height: 16),

                // Priority Selection
                const Text('Prioritas Penanganan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 8),
                Row(
                  children: ['rendah', 'sedang', 'tinggi'].map((prio) {
                    final isSelected = _selectedPriority == prio;
                    Color color = Colors.grey;
                    if (prio == 'sedang') color = AppColors.warning;
                    if (prio == 'tinggi') color = AppColors.danger;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: ChoiceChip(
                        label: Text(prio.toUpperCase()),
                        selected: isSelected,
                        selectedColor: color,
                        labelStyle: TextStyle(color: isSelected ? Colors.white : color, fontWeight: FontWeight.bold),
                        onSelected: (val) {
                          if (val) setState(() => _selectedPriority = prio);
                        },
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),

                AppTextField(
                  controller: _descriptionController,
                  labelText: 'Deskripsi Kerusakan',
                  hintText: 'Jelaskan detail kerusakan minimal 20 karakter...',
                  prefixIcon: Icons.description,
                  maxLines: 4,
                  validator: (v) {
                    final req = Validators.required(v, fieldName: 'Deskripsi kerusakan');
                    if (req != null) return req;
                    if (v!.trim().length < 20) {
                      return 'Deskripsi terlalu singkat (minimal 20 karakter)';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
        );

      case 2: // Step 3: Photos Upload
        return Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Unggah Foto Kerusakan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 6),
              const Text('Upload foto kondisi toilet terkini sebagai bukti pelaporan (Maksimal 5 foto).', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
              const SizedBox(height: 20),
              
              Expanded(
                child: PhotoGridView(
                  photos: _selectedPhotos,
                  maxPhotos: 5,
                  onDelete: (idx) {
                    setState(() {
                      _selectedPhotos.removeAt(idx);
                    });
                  },
                  onAdd: _pickPhoto,
                ),
              ),
            ],
          ),
        );

      case 3: // Step 4: Review
        final categories = categoriesAsync.value ?? [];
        final categoryMatch = categories.where((c) => c.id == _selectedCategoryId);
        final categoryName = categoryMatch.isNotEmpty ? categoryMatch.first.name : 'Lainnya';

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Ringkasan Laporan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              const SizedBox(height: 12),
              
              _buildReviewRow('Lokasi Toilet', _selectedToilet!.name),
              _buildReviewRow('Judul Laporan', _titleController.text),
              _buildReviewRow('Kategori', categoryName),
              _buildReviewRow('Prioritas', _selectedPriority.toUpperCase()),
              _buildReviewRow('Deskripsi', _descriptionController.text),
              
              const SizedBox(height: 16),
              const Text('Lampiran Foto:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.textSecondary)),
              const SizedBox(height: 8),
              _selectedPhotos.isEmpty
                  ? const Text('Tidak ada foto dilampirkan', style: TextStyle(fontStyle: FontStyle.italic, color: Colors.grey))
                  : SizedBox(
                      height: 80,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: _selectedPhotos.length,
                        itemBuilder: (context, idx) => Container(
                          width: 80,
                          margin: const EdgeInsets.only(right: 8),
                          decoration: BoxDecoration(borderRadius: BorderRadius.circular(8)),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: SelectedImageWidget(file: _selectedPhotos[idx], fit: BoxFit.cover),
                          ),
                        ),
                      ),
                    ),
            ],
          ),
        );

      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildReviewRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, fontWeight: FontWeight.w500)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
          const Divider(height: 16, color: AppColors.divider),
        ],
      ),
    );
  }
}
