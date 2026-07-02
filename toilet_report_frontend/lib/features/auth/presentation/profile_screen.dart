import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../providers/auth_provider.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _isUploading = false;

  Future<void> _pickAndUploadAvatar() async {
    final picker = ImagePicker();
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Ubah Foto Profil',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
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
          _isUploading = true;
        });

        try {
          await ref.read(authProvider.notifier).uploadAvatar(pickedFile);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Foto profil berhasil diperbarui!'),
                backgroundColor: AppColors.success,
              ),
            );
          }
        } catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Gagal mengunggah foto: $e'),
                backgroundColor: AppColors.danger,
              ),
            );
          }
        } finally {
          if (mounted) {
            setState(() {
              _isUploading = false;
            });
          }
        }
      }
    }
  }

  void _showLogoutConfirmation() {
    showDialog(
      context: context,
      builder: (context) => ConfirmDialog(
        title: 'Keluar Akun',
        message: 'Apakah Anda yakin ingin keluar dari aplikasi ToiletReport?',
        confirmText: 'Keluar',
        isDanger: true,
        onConfirm: () async {
          await ref.read(authProvider.notifier).logout();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final user = authState.user;

    if (user == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    // Determine avatar image source
    ImageProvider avatarImage;
    if (user.avatar != null && user.avatar!.isNotEmpty) {
      // If it contains http or https, load it directly, else construct backend storage URL
      final avatarUrl = user.avatar!.startsWith('http')
          ? user.avatar!
          : '${ApiConstants.baseUrl.replaceAll('/api/v1', '')}/storage/${user.avatar}';
      avatarImage = CachedNetworkImageProvider(avatarUrl);
    } else {
      avatarImage = const AssetImage('assets/images/default_avatar.png'); // Fallback local placeholder
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil Pengguna'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: AppColors.danger),
            onPressed: _showLogoutConfirmation,
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 12),
            // Avatar upload container
            Center(
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 60,
                    backgroundColor: AppColors.border,
                    backgroundImage: user.avatar != null && user.avatar!.isNotEmpty ? avatarImage : null,
                    child: user.avatar == null || user.avatar!.isEmpty
                        ? const Icon(Icons.person, size: 60, color: AppColors.textSecondary)
                        : null,
                  ),
                  if (_isUploading)
                    const Positioned.fill(
                      child: CircleAvatar(
                        radius: 60,
                        backgroundColor: Colors.black38,
                        child: CircularProgressIndicator(color: Colors.white),
                      ),
                    ),
                  Positioned(
                    bottom: 0,
                    right: 4,
                    child: InkWell(
                      onTap: _isUploading ? null : _pickAndUploadAvatar,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.camera_alt,
                          size: 18,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            // User Name and Role Badge
            Text(
              user.name,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.08),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                user.role.toUpperCase(),
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
            ),
            const SizedBox(height: 32),

            // Profile info items list
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: AppColors.border),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    _buildInfoTile(Icons.email_outlined, 'Alamat Email', user.email),
                    if (user.nimNip != null && user.nimNip!.isNotEmpty) ...[
                      const Divider(color: AppColors.divider, height: 24),
                      _buildInfoTile(
                        Icons.badge_outlined,
                        user.role.toLowerCase() == 'mahasiswa' ? 'NIM Mahasiswa' : 'NIP Pengajar',
                        user.nimNip!,
                      ),
                    ],
                    const Divider(color: AppColors.divider, height: 24),
                    _buildInfoTile(
                      Icons.phone_outlined,
                      'Nomor Telepon',
                      user.phone != null && user.phone!.isNotEmpty ? user.phone! : 'Belum diatur',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),

            // Profile actions
            AppButton(
              text: 'Ubah Data Profil',
              variant: AppButtonVariant.primary,
              icon: Icons.edit_outlined,
              onPressed: () => context.push('/profile/edit'),
            ),
            const SizedBox(height: 12),
            AppButton(
              text: 'Ganti Kata Sandi',
              variant: AppButtonVariant.outline,
              icon: Icons.lock_outline,
              onPressed: () => context.push('/profile/change-password'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoTile(IconData icon, String title, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(icon, color: AppColors.textSecondary, size: 22),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 3),
              Text(
                value,
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
