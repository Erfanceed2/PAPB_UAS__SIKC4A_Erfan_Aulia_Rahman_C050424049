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
import '../providers/toilet_provider.dart';

class AddToiletScreen extends ConsumerStatefulWidget {
  const AddToiletScreen({super.key});

  @override
  ConsumerState<AddToiletScreen> createState() => _AddToiletScreenState();
}

class _AddToiletScreenState extends ConsumerState<AddToiletScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _buildingController = TextEditingController(text: 'Gedung A');
  final _floorController = TextEditingController();
  final _toiletNumberController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _latitudeController = TextEditingController();
  final _longitudeController = TextEditingController();

  String _selectedType = 'umum';
  String _selectedCondition = 'baik';
  String _selectedStatus = 'aktif';
  XFile? _selectedPhoto;
  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _floorController.dispose();
    _toiletNumberController.dispose();
    _descriptionController.dispose();
    _latitudeController.dispose();
    _longitudeController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(imageQuality: 70, maxWidth: 600, source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _selectedPhoto = pickedFile;
      });
    }
  }

  void _handleSubmit() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isSaving = true;
      });

      try {
        final repo = ref.read(toiletRepositoryProvider);
        await repo.createToilet(
          name: _nameController.text.trim(),
          building: _buildingController.text.trim(),
          floor: _floorController.text.trim(),
          toiletNumber: _toiletNumberController.text.trim().isEmpty ? null : _toiletNumberController.text.trim(),
          type: _selectedType,
          condition: _selectedCondition,
          status: _selectedStatus,
          description: _descriptionController.text.trim().isEmpty ? null : _descriptionController.text.trim(),
          latitude: double.tryParse(_latitudeController.text),
          longitude: double.tryParse(_longitudeController.text),
          photoFile: _selectedPhoto,
        );

        ref.read(toiletListProvider.notifier).fetchToilets();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Toilet baru berhasil ditambahkan!'), backgroundColor: AppColors.success),
          );
          context.pop();
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Gagal menambahkan toilet: $e'), backgroundColor: AppColors.danger),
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
      message: 'Menambahkan toilet baru...',
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Tambah Toilet Baru'),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextField(
                  controller: _nameController,
                  labelText: 'Nama Toilet',
                  hintText: 'Contoh: Toilet Lantai 1 Gedung A (Pria)',
                  prefixIcon: Icons.wc,
                  validator: (v) => Validators.required(v, fieldName: 'Nama toilet'),
                ),
                const SizedBox(height: 16),
                
                // Building input (or dropdown)
                AppTextField(
                  controller: _buildingController,
                  labelText: 'Gedung',
                  hintText: 'Contoh: Gedung A',
                  prefixIcon: Icons.business,
                  validator: (v) => Validators.required(v, fieldName: 'Nama gedung'),
                ),
                const SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(
                      child: AppTextField(
                        controller: _floorController,
                        labelText: 'Lantai',
                        hintText: 'Contoh: 1',
                        prefixIcon: Icons.layers_outlined,
                        keyboardType: TextInputType.number,
                        validator: (v) => Validators.required(v, fieldName: 'Nomor lantai'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppTextField(
                        controller: _toiletNumberController,
                        labelText: 'No. Ruangan (Opsional)',
                        hintText: 'Contoh: A-101',
                        prefixIcon: Icons.room_outlined,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Selection fields row
                Row(
                  children: [
                    Expanded(
                      child: _buildDropdown('Tipe Toilet', _selectedType, const [
                        DropdownMenuItem(value: 'pria', child: Text('Pria')),
                        DropdownMenuItem(value: 'wanita', child: Text('Wanita')),
                        DropdownMenuItem(value: 'umum', child: Text('Umum')),
                      ], (val) {
                        if (val != null) setState(() => _selectedType = val);
                      }),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildDropdown('Kondisi Awal', _selectedCondition, const [
                        DropdownMenuItem(value: 'baik', child: Text('Baik')),
                        DropdownMenuItem(value: 'rusak_ringan', child: Text('Rusak Ringan')),
                        DropdownMenuItem(value: 'rusak_berat', child: Text('Rusak Berat')),
                      ], (val) {
                        if (val != null) setState(() => _selectedCondition = val);
                      }),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                _buildDropdown('Status Operasional', _selectedStatus, const [
                  DropdownMenuItem(value: 'aktif', child: Text('Aktif')),
                  DropdownMenuItem(value: 'nonaktif', child: Text('Nonaktif')),
                  DropdownMenuItem(value: 'dalam_perbaikan', child: Text('Dalam Perbaikan')),
                ], (val) {
                  if (val != null) setState(() => _selectedStatus = val);
                }),
                const SizedBox(height: 16),

                AppTextField(
                  controller: _descriptionController,
                  labelText: 'Deskripsi Tambahan (Opsional)',
                  hintText: 'Tuliskan instruksi atau keterangan lokasi...',
                  prefixIcon: Icons.description_outlined,
                  maxLines: 3,
                ),
                const SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(
                      child: AppTextField(
                        controller: _latitudeController,
                        labelText: 'Latitude (Opsional)',
                        hintText: '-6.20000',
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppTextField(
                        controller: _longitudeController,
                        labelText: 'Longitude (Opsional)',
                        hintText: '106.8166',
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Photo picker preview
                const Text(
                  'Foto Toilet',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: _pickPhoto,
                  child: Container(
                    height: 150,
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
                              Icon(Icons.add_photo_alternate_outlined, size: 36, color: Colors.grey),
                              SizedBox(height: 8),
                              Text('Pilih Foto Toilet dari Galeri', style: TextStyle(color: Colors.grey, fontSize: 13)),
                            ],
                          ),
                  ),
                ),
                const SizedBox(height: 32),

                AppButton(
                  text: 'Simpan Toilet',
                  onPressed: _handleSubmit,
                  isLoading: _isSaving,
                  icon: Icons.save,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDropdown(String label, String value, List<DropdownMenuItem<String>> items, Function(String?) onChanged) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border, width: 1.0),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: DropdownButtonHideUnderline(
        child: DropdownButtonFormField<String>(
          initialValue: value,
          decoration: InputDecoration(
            labelText: label,
            labelStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
            border: InputBorder.none,
          ),
          items: items,
          onChanged: onChanged,
        ),
      ),
    );
  }
}
