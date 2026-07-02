import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/skeleton_loader.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../auth/domain/user_model.dart';
import '../../auth/providers/auth_provider.dart';

class UserManagementScreen extends ConsumerStatefulWidget {
  const UserManagementScreen({super.key});

  @override
  ConsumerState<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends ConsumerState<UserManagementScreen> {
  final _searchController = TextEditingController();
  List<User> _users = [];
  bool _isLoading = false;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _fetchUsers();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchUsers() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final repo = ref.read(authRepositoryProvider);
      final list = await repo.getUsers(search: _searchController.text.trim());
      setState(() {
        _users = list;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  void _handleToggleActive(User user) async {
    final originalState = user.isActive;
    setState(() {
      user = user.copyWith(isActive: !originalState);
    });

    try {
      final repo = ref.read(authRepositoryProvider);
      await repo.toggleUserActive(user.id);
      _fetchUsers();
    } catch (e) {
      // revert on failure
      setState(() {
        user = user.copyWith(isActive: originalState);
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal mengubah status aktif: $e'), backgroundColor: AppColors.danger),
        );
      }
    }
  }

  void _handleDeleteUser(User user) {
    showDialog(
      context: context,
      builder: (context) => ConfirmDialog(
        title: 'Hapus Pengguna',
        message: 'Apakah Anda yakin ingin menghapus akun ${user.name} secara permanen?',
        confirmText: 'Hapus',
        isDanger: true,
        onConfirm: () async {
          try {
            final repo = ref.read(authRepositoryProvider);
            await repo.deleteUser(user.id);
            _fetchUsers();
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Pengguna berhasil dihapus!'), backgroundColor: AppColors.success),
              );
            }
          } catch (e) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Gagal menghapus pengguna: $e'), backgroundColor: AppColors.danger),
              );
            }
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(authProvider).user;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Pengguna'),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/admin/users/add').then((_) => _fetchUsers()),
        child: const Icon(Icons.person_add_alt_outlined),
      ),
      body: Column(
        children: [
          // Search box
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Cari nama, email, NIM/NIP...',
                  hintStyle: const TextStyle(color: AppColors.textLight, fontSize: 14),
                  prefixIcon: const Icon(Icons.search, color: AppColors.textSecondary),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, size: 18),
                          onPressed: () {
                            _searchController.clear();
                            _fetchUsers();
                          },
                        )
                      : null,
                ),
                onChanged: (val) {
                  setState(() {});
                  _fetchUsers();
                },
              ),
            ),
          ),

          // User list view
          Expanded(
            child: RefreshIndicator(
              onRefresh: _fetchUsers,
              child: _isLoading
                  ? ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: 4,
                      itemBuilder: (context, idx) => const Padding(
                        padding: EdgeInsets.only(bottom: 12.0),
                        child: SkeletonLoader(height: 80, borderRadius: 12),
                      ),
                    )
                  : _errorMessage.isNotEmpty
                      ? Center(child: Text(_errorMessage))
                      : _users.isEmpty
                          ? const EmptyStateWidget(
                              icon: Icons.people_outline,
                              title: 'Pengguna Tidak Ditemukan',
                              description: 'Tidak ada data pengguna yang cocok dengan pencarian Anda.',
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              itemCount: _users.length,
                              itemBuilder: (context, idx) {
                                final user = _users[idx];
                                final isMe = user.id == currentUser?.id;

                                return Card(
                                  elevation: 0,
                                  margin: const EdgeInsets.only(bottom: 12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    side: const BorderSide(color: AppColors.border, width: 1),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(12.0),
                                    child: Row(
                                      children: [
                                        CircleAvatar(
                                          backgroundColor: AppColors.primary.withOpacity(0.08),
                                          child: Text(
                                            user.name.substring(0, 1).toUpperCase(),
                                            style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary),
                                          ),
                                        ),
                                        const SizedBox(width: 16),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                user.name + (isMe ? ' (Anda)' : ''),
                                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                              const SizedBox(height: 3),
                                              Text(user.email, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                                              const SizedBox(height: 4),
                                              Row(
                                                children: [
                                                  Container(
                                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                                    decoration: BoxDecoration(
                                                      color: AppColors.primary.withOpacity(0.06),
                                                      borderRadius: BorderRadius.circular(4),
                                                    ),
                                                    child: Text(
                                                      user.role.toUpperCase(),
                                                      style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.primary),
                                                    ),
                                                  ),
                                                  if (user.nimNip != null && user.nimNip!.isNotEmpty) ...[
                                                    const SizedBox(width: 6),
                                                    Text(
                                                      user.nimNip!,
                                                      style: const TextStyle(fontSize: 11, color: AppColors.textLight),
                                                    ),
                                                  ],
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                        // Edit / Active state switch
                                        if (!isMe) ...[
                                          Switch(
                                            value: user.isActive,
                                            activeThumbColor: AppColors.success,
                                            onChanged: (val) => _handleToggleActive(user),
                                          ),
                                          IconButton(
                                            icon: const Icon(Icons.edit_outlined, color: AppColors.textSecondary, size: 20),
                                            onPressed: () => context.push('/admin/users/${user.id}/edit').then((_) => _fetchUsers()),
                                          ),
                                          IconButton(
                                            icon: const Icon(Icons.delete_outline, color: AppColors.danger, size: 20),
                                            onPressed: () => _handleDeleteUser(user),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
            ),
          ),
        ],
      ),
    );
  }
}
