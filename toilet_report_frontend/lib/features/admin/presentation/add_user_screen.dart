import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/loading_overlay.dart';
import '../../auth/providers/auth_provider.dart';

class AddUserScreen extends ConsumerStatefulWidget {
  const AddUserScreen({super.key});

  @override
  ConsumerState<AddUserScreen> createState() => _AddUserScreenState();
}

class _AddUserScreenState extends ConsumerState<AddUserScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _phoneController = TextEditingController();
  final _nimNipController = TextEditingController();

  String _selectedRole = 'mahasiswa';
  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _phoneController.dispose();
    _nimNipController.dispose();
    super.dispose();
  }

  void _handleSubmit() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isSaving = true;
      });

      try {
        final repo = ref.read(authRepositoryProvider);
        await repo.createUser(
          name: _nameController.text.trim(),
          email: _emailController.text.trim(),
          password: _passwordController.text,
          role: _selectedRole,
          nimNip: _nimNipController.text.trim().isEmpty ? null : _nimNipController.text.trim(),
          phone: _phoneController.text.trim().isEmpty ? null : _phoneController.text.trim(),
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Pengguna baru berhasil ditambahkan!'), backgroundColor: AppColors.success),
          );
          context.pop();
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Gagal menambahkan pengguna: $e'), backgroundColor: AppColors.danger),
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
      message: 'Menambahkan pengguna...',
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Tambah Pengguna Baru'),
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
                  hintText: 'Contoh: user@kampus.ac.id',
                  prefixIcon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  validator: Validators.email,
                  readOnly: _isSaving,
                ),
                const SizedBox(height: 16),

                // Role dropdown selection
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
                  labelText: 'Kata Sandi Awal',
                  hintText: 'Min. 8 Karakter',
                  prefixIcon: Icons.lock_outline,
                  isPassword: true,
                  validator: Validators.password,
                  readOnly: _isSaving,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _confirmPasswordController,
                  labelText: 'Konfirmasi Kata Sandi',
                  hintText: 'Masukkan ulang kata sandi',
                  prefixIcon: Icons.lock_reset_outlined,
                  isPassword: true,
                  validator: (v) {
                    if (v != _passwordController.text) {
                      return 'Konfirmasi kata sandi tidak cocok';
                    }
                    return Validators.required(v, fieldName: 'Konfirmasi kata sandi');
                  },
                  readOnly: _isSaving,
                  textInputAction: TextInputAction.done,
                ),
                const SizedBox(height: 32),

                AppButton(
                  text: 'Simpan Pengguna',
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
