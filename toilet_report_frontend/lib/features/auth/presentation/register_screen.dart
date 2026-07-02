import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../providers/auth_provider.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _phoneController = TextEditingController();
  final _nimNipController = TextEditingController();

  String _selectedRole = 'mahasiswa';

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

  void _handleRegister() async {
    if (_formKey.currentState!.validate()) {
      FocusScope.of(context).unfocus();

      await ref.read(authProvider.notifier).register(
            name: _nameController.text.trim(),
            email: _emailController.text.trim(),
            password: _passwordController.text,
            passwordConfirmation: _confirmPasswordController.text,
            role: _selectedRole,
            nimNip: _nimNipController.text.trim(),
            phone: _phoneController.text.trim().isEmpty ? null : _phoneController.text.trim(),
          );

      final authState = ref.read(authProvider);
      if (authState.status == AuthStatus.error && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(authState.errorMessage ?? 'Registrasi gagal. Silakan coba lagi.'),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final isLoading = authState.status == AuthStatus.loading;
    final isStudentOrLecturer = _selectedRole == 'mahasiswa' || _selectedRole == 'dosen';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Buat Akun Baru'),
        backgroundColor: Colors.transparent,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Daftar Akun',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Lengkapi formulir di bawah ini untuk mendaftar',
                    style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),

                  // Fields
                  AppTextField(
                    controller: _nameController,
                    labelText: 'Nama Lengkap',
                    hintText: 'Nama lengkap Anda',
                    prefixIcon: Icons.person_outline,
                    validator: (v) => Validators.required(v, fieldName: 'Nama lengkap'),
                    readOnly: isLoading,
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    controller: _emailController,
                    labelText: 'Alamat Email',
                    hintText: 'nama@kampus.ac.id',
                    prefixIcon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                    validator: Validators.email,
                    readOnly: isLoading,
                  ),
                  const SizedBox(height: 16),
                  
                  // Role Dropdown Selection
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
                          prefixIcon: Icon(Icons.security, color: AppColors.textSecondary, size: 20),
                        ),
                        items: const [
                          DropdownMenuItem(value: 'mahasiswa', child: Text('Mahasiswa')),
                          DropdownMenuItem(value: 'dosen', child: Text('Dosen')),
                          DropdownMenuItem(value: 'petugas', child: Text('Petugas Kebersihan')),
                          DropdownMenuItem(value: 'admin', child: Text('Admin Kampus')),
                        ],
                        onChanged: isLoading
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

                  // NIM/NIP input (conditional)
                  if (isStudentOrLecturer) ...[
                    AppTextField(
                      controller: _nimNipController,
                      labelText: _selectedRole == 'mahasiswa' ? 'NIM Mahasiswa' : 'NIP Dosen',
                      hintText: 'Masukkan NIM/NIP Anda',
                      prefixIcon: Icons.badge_outlined,
                      validator: Validators.nimNip,
                      readOnly: isLoading,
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
                    readOnly: isLoading,
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    controller: _passwordController,
                    labelText: 'Password',
                    hintText: 'Min. 8 Karakter',
                    prefixIcon: Icons.lock_outline,
                    isPassword: true,
                    validator: Validators.password,
                    readOnly: isLoading,
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    controller: _confirmPasswordController,
                    labelText: 'Konfirmasi Password',
                    hintText: 'Masukkan ulang password Anda',
                    prefixIcon: Icons.lock_reset_outlined,
                    isPassword: true,
                    validator: (v) {
                      if (v != _passwordController.text) {
                        return 'Konfirmasi password tidak cocok';
                      }
                      return Validators.required(v, fieldName: 'Konfirmasi password');
                    },
                    readOnly: isLoading,
                    textInputAction: TextInputAction.done,
                  ),
                  const SizedBox(height: 24),

                  // Register Button
                  AppButton(
                    text: 'Daftar Sekarang',
                    onPressed: _handleRegister,
                    isLoading: isLoading,
                    icon: Icons.person_add,
                  ),
                  const SizedBox(height: 24),

                  // Link back to Login
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'Sudah punya akun? ',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                      GestureDetector(
                        onTap: isLoading ? null : () => context.pop(),
                        child: const Text(
                          'Masuk',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
