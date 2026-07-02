import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/loading_overlay.dart';
import '../../auth/providers/auth_provider.dart';

class EditUserScreen extends ConsumerStatefulWidget {
  final int id;

  const EditUserScreen({super.key, required this.id});

  @override
  ConsumerState<EditUserScreen> createState() => _EditUserScreenState();
}

class _EditUserScreenState extends ConsumerState<EditUserScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _phoneController = TextEditingController();
  final _nimNipController = TextEditingController();

  String _selectedRole = 'mahasiswa';
  bool _isSaving = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserDetails();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    _nimNipController.dispose();
    super.dispose();
  }

  void _loadUserDetails() async {
    try {
      final repo = ref.read(authRepositoryProvider);
      final user = await repo.getUser(widget.id);
      
      setState(() {
        _nameController.text = user.name;
        _emailController.text = user.email;
        _phoneController.text = user.phone ?? '';
        _nimNipController.text = user.nimNip ?? '';
        _selectedRole = user.role;
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal mengambil detail pengguna: $e'), backgroundColor: AppColors.danger),
        );
        context.pop();
      }
    }
  }

  void _handleSubmit() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isSaving = true;
      });

      try {
        final repo = ref.read(authRepositoryProvider);
        await repo.updateUser(
          widget.id,
          name: _nameController.text.trim(),
          email: _emailController.text.trim(),
          password: _passwordController.text.isEmpty ? null : _passwordController.text,
          role: _selectedRole,
          nimNip: _nimNipController.text.trim().isEmpty ? null : _nimNipController.text.trim(),
          phone: _phoneController.text.trim().isEmpty ? null : _phoneController.text.trim(),
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Data pengguna berhasil diperbarui!'), backgroundColor: AppColors.success),
          );
          context.pop();
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Gagal memperbarui data pengguna: $e'), backgroundColor: AppColors.danger),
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
    final isStudentOrLecturer = _selectedRole == 'mahasiswa' || _selectedRole == 'dosen';

    return LoadingOverlay(
      isLoading: _isSaving,
      message: 'Menyimpan perubahan...',
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Edit Pengguna'),
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AppTextField(
                        controller: _nameController,
                        labelText: 'Nama Lengkap',
                        hintText: 'Masukkan nama lengkap',
                        prefixIcon: Icons.person_outline,
                        validator: (v) => Validators.required(v, fieldName: 'Nama lengkap'),
                        readOnly: _isSaving,
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        controller: _emailController,
                        labelText: 'Alamat Email',
                        hintText: 'user@kampus.ac.id',
                        prefixIcon: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                        validator: Validators.email,
                        readOnly: _isSaving,
                      ),
                      const SizedBox(height: 16),

                      // Role selection
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.border, width: 1.0),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButtonFormField<String>(
                            initialValue: _selectedRole,
                            decoration: const InputDecoration(
                              labelText: 'Role Pengguna',
                              labelStyle: TextStyle(color: AppColors.textSecondary, fontSize: 14),
                              border: InputBorder.none,
                            ),
                            items: const [
                              DropdownMenuItem(value: 'mahasiswa', child: Text('Mahasiswa')),
                              DropdownMenuItem(value: 'dosen', child: Text('Dosen')),
                              DropdownMenuItem(value: 'petugas', child: Text('Petugas Kebersihan')),
                              DropdownMenuItem(value: 'admin', child: Text('Admin Kampus')),
                            ],
                            onChanged: _isSaving
                                ? null
                                : (value) {
                                    if (value != null) {
                                      setState(() {
                                        _selectedRole = value;
                                      });
                                    }
                                  },
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Conditionally display NIM/NIP
                      if (isStudentOrLecturer) ...[
                        AppTextField(
                          controller: _nimNipController,
                          labelText: _selectedRole == 'mahasiswa' ? 'NIM Mahasiswa' : 'NIP Pengajar',
                          hintText: 'Masukkan NIM/NIP',
                          prefixIcon: Icons.badge_outlined,
                          validator: Validators.nimNip,
                          readOnly: _isSaving,
                        ),
                        const SizedBox(height: 16),
                      ],

                      AppTextField(
                        controller: _phoneController,
                        labelText: 'Nomor Telepon (Opsional)',
                        hintText: '0812xxxxxxxx',
                        prefixIcon: Icons.phone_outlined,
                        keyboardType: TextInputType.phone,
                        validator: Validators.phone,
                        readOnly: _isSaving,
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        controller: _passwordController,
                        labelText: 'Kata Sandi Baru (Kosongkan jika tidak diubah)',
                        hintText: 'Min. 8 Karakter',
                        prefixIcon: Icons.lock_outline,
                        isPassword: true,
                        readOnly: _isSaving,
                      ),
                      const SizedBox(height: 32),

                      AppButton(
                        text: 'Simpan Perubahan',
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
}
