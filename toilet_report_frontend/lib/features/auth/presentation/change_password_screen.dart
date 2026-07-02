import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/loading_overlay.dart';
import '../providers/auth_provider.dart';

class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  ConsumerState<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends ConsumerState<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isSaving = false;

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _handleSave() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isSaving = true;
      });

      try {
        final repository = ref.read(authRepositoryProvider);
        await repository.changePassword(
          currentPassword: _currentPasswordController.text,
          password: _newPasswordController.text,
          passwordConfirmation: _confirmPasswordController.text,
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Kata sandi berhasil diubah!'),
              backgroundColor: AppColors.success,
            ),
          );
          context.pop();
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Gagal mengubah kata sandi: $e'),
              backgroundColor: AppColors.danger,
            ),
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
      message: 'Mengubah kata sandi...',
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Ganti Kata Sandi'),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 12),
                AppTextField(
                  controller: _currentPasswordController,
                  labelText: 'Kata Sandi Saat Ini',
                  hintText: 'Masukkan kata sandi lama Anda',
                  prefixIcon: Icons.lock_outline,
                  isPassword: true,
                  validator: (v) => Validators.required(v, fieldName: 'Kata sandi saat ini'),
                  readOnly: _isSaving,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _newPasswordController,
                  labelText: 'Kata Sandi Baru',
                  hintText: 'Min. 8 Karakter',
                  prefixIcon: Icons.lock_open_outlined,
                  isPassword: true,
                  validator: Validators.password,
                  readOnly: _isSaving,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _confirmPasswordController,
                  labelText: 'Konfirmasi Kata Sandi Baru',
                  hintText: 'Masukkan ulang kata sandi baru Anda',
                  prefixIcon: Icons.lock_reset_outlined,
                  isPassword: true,
                  validator: (v) {
                    if (v != _newPasswordController.text) {
                      return 'Konfirmasi kata sandi tidak cocok';
                    }
                    return Validators.required(v, fieldName: 'Konfirmasi kata sandi baru');
                  },
                  readOnly: _isSaving,
                  textInputAction: TextInputAction.done,
                ),
                const SizedBox(height: 32),
                AppButton(
                  text: 'Perbarui Kata Sandi',
                  onPressed: _handleSave,
                  isLoading: _isSaving,
                  icon: Icons.vpn_key_outlined,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
