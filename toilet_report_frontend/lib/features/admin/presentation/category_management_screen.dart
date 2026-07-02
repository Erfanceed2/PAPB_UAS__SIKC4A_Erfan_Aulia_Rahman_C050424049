import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/skeleton_loader.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../report/domain/report_model.dart';
import '../../report/providers/report_provider.dart';

class CategoryManagementScreen extends ConsumerStatefulWidget {
  const CategoryManagementScreen({super.key});

  @override
  ConsumerState<CategoryManagementScreen> createState() => _CategoryManagementScreenState();
}

class _CategoryManagementScreenState extends ConsumerState<CategoryManagementScreen> {
  bool _isSaving = false;

  void _showCategoryFormDialog([DamageCategory? category]) {
    final nameController = TextEditingController(text: category?.name ?? '');
    final descController = TextEditingController(text: category?.description ?? '');
    final iconController = TextEditingController(text: category?.icon ?? 'more_horiz');
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(
            category == null ? 'Tambah Kategori Baru' : 'Edit Kategori',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText: 'Nama Kategori', border: OutlineInputBorder()),
                    validator: (v) => v == null || v.trim().isEmpty ? 'Nama wajib diisi' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: descController,
                    decoration: const InputDecoration(labelText: 'Deskripsi Kategori', border: OutlineInputBorder()),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: iconController,
                    decoration: const InputDecoration(labelText: 'Identifier Icon (Material)', border: OutlineInputBorder()),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: _isSaving ? null : () => Navigator.of(context).pop(),
              child: const Text('Batal', style: TextStyle(color: AppColors.textSecondary)),
            ),
            ElevatedButton(
              onPressed: _isSaving
                  ? null
                  : () async {
                      if (formKey.currentState!.validate()) {
                        setModalState(() {
                          _isSaving = true;
                        });

                        try {
                          final repo = ref.read(reportRepositoryProvider);
                          if (category == null) {
                            await repo.createCategory(
                              name: nameController.text.trim(),
                              description: descController.text.trim().isEmpty ? null : descController.text.trim(),
                              icon: iconController.text.trim(),
                            );
                          } else {
                            await repo.updateCategory(
                              category.id,
                              name: nameController.text.trim(),
                              description: descController.text.trim().isEmpty ? null : descController.text.trim(),
                              icon: iconController.text.trim(),
                            );
                          }

                          ref.invalidate(categoriesProvider);
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(category == null ? 'Kategori berhasil ditambahkan!' : 'Kategori berhasil diperbarui!'),
                                backgroundColor: AppColors.success,
                              ),
                            );
                            Navigator.of(context).pop(); // close dialog
                          }
                        } catch (e) {
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Gagal menyimpan kategori: $e'), backgroundColor: AppColors.danger),
                            );
                          }
                        } finally {
                          setModalState(() {
                            _isSaving = false;
                          });
                        }
                      }
                    },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
              child: _isSaving
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  void _handleDeleteCategory(DamageCategory category) {
    showDialog(
      context: context,
      builder: (context) => ConfirmDialog(
        title: 'Hapus Kategori',
        message: 'Apakah Anda yakin ingin menghapus kategori "${category.name}"? Pelaporan lama yang menggunakan kategori ini bisa terkena dampaknya.',
        confirmText: 'Hapus',
        isDanger: true,
        onConfirm: () async {
          try {
            final repo = ref.read(reportRepositoryProvider);
            await repo.deleteCategory(category.id);
            ref.invalidate(categoriesProvider);
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Kategori berhasil dihapus!'), backgroundColor: AppColors.success),
              );
            }
          } catch (e) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Gagal menghapus kategori: $e'), backgroundColor: AppColors.danger),
              );
            }
          }
        },
      ),
    );
  }

  IconData _getCategoryIcon(String? iconName) {
    switch (iconName?.toLowerCase()) {
      case 'water_tap':
      case 'tap':
        return Icons.water_drop_outlined;
      case 'washbasin':
      case 'basin':
        return Icons.soap_outlined;
      case 'door':
        return Icons.door_front_door_outlined;
      case 'toilet_clog':
      case 'toilet':
        return Icons.wc_outlined;
      case 'scent':
      case 'odor':
        return Icons.wind_power_outlined;
      case 'lightbulb':
      case 'light':
        return Icons.lightbulb_outline;
      default:
        return Icons.more_horiz;
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(categoriesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Kategori Kerusakan'),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCategoryFormDialog(),
        child: const Icon(Icons.add),
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(categoriesProvider),
        child: categoriesAsync.when(
          data: (categories) => categories.isEmpty
              ? const EmptyStateWidget(
                  icon: Icons.category_outlined,
                  title: 'Kategori Kosong',
                  description: 'Belum ada kategori kerusakan yang didaftarkan.',
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: categories.length,
                  itemBuilder: (context, idx) {
                    final cat = categories[idx];
                    return Card(
                      elevation: 0,
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: const BorderSide(color: AppColors.border, width: 1),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withOpacity(0.08),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(_getCategoryIcon(cat.icon), color: AppColors.primary, size: 24),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    cat.name,
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                  ),
                                  if (cat.description != null && cat.description!.isNotEmpty) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      cat.description!,
                                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.edit_outlined, color: AppColors.textSecondary),
                              onPressed: () => _showCategoryFormDialog(cat),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, color: AppColors.danger),
                              onPressed: () => _handleDeleteCategory(cat),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
          loading: () => ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: 4,
            itemBuilder: (context, idx) => const Padding(
              padding: EdgeInsets.only(bottom: 12.0),
              child: SkeletonLoader(height: 80, borderRadius: 12),
            ),
          ),
          error: (err, _) => Center(child: Text('Gagal mengambil data kategori: $err')),
        ),
      ),
    );
  }
}
