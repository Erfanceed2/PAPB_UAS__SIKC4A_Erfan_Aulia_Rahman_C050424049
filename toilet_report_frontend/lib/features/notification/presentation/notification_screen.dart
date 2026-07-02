import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/skeleton_loader.dart';
import '../providers/notification_provider.dart';

class NotificationScreen extends ConsumerStatefulWidget {
  const NotificationScreen({super.key});

  @override
  ConsumerState<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends ConsumerState<NotificationScreen> {
  @override
  void initState() {
    super.initState();
    // Fetch notifications on load
    Future.microtask(() => ref.read(notificationProvider.notifier).fetchNotifications());
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(notificationProvider);
    final notifier = ref.read(notificationProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifikasi'),
        actions: state.notifications.isNotEmpty
            ? [
                TextButton(
                  onPressed: () => notifier.markAllAsRead(),
                  child: const Text('Tandai Semua Dibaca', style: TextStyle(fontSize: 12)),
                ),
              ]
            : null,
      ),
      body: RefreshIndicator(
        onRefresh: () => notifier.fetchNotifications(),
        child: state.isLoading
            ? ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: 4,
                itemBuilder: (context, idx) => const Padding(
                  padding: EdgeInsets.only(bottom: 12.0),
                  child: SkeletonLoader(height: 70, borderRadius: 12),
                ),
              )
            : state.errorMessage != null
                ? Center(child: Text(state.errorMessage!))
                : state.notifications.isEmpty
                    ? const EmptyStateWidget(
                        icon: Icons.notifications_none_outlined,
                        title: 'Tidak Ada Notifikasi',
                        description: 'Semua kabar terbaru akan tampil di sini jika Anda menerima pembaruan.',
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        itemCount: state.notifications.length,
                        itemBuilder: (context, index) {
                          final notif = state.notifications[index];
                          final timeStr = DateFormat('dd MMM, HH:mm').format(notif.createdAt);

                          return Dismissible(
                            key: Key(notif.id.toString()),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 20),
                              color: AppColors.danger,
                              child: const Icon(Icons.delete, color: Colors.white),
                            ),
                            onDismissed: (direction) {
                              notifier.deleteNotification(notif.id);
                            },
                            child: Container(
                              color: notif.isRead ? Colors.transparent : AppColors.primary.withOpacity(0.04),
                              child: ListTile(
                                leading: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: (notif.isRead ? Colors.grey[200] : AppColors.primaryLight)!.withOpacity(0.5),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    notif.isRead ? Icons.notifications_none : Icons.notifications_active,
                                    color: notif.isRead ? Colors.grey : AppColors.primary,
                                    size: 20,
                                  ),
                                ),
                                title: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        notif.title,
                                        style: TextStyle(
                                          fontWeight: notif.isRead ? FontWeight.normal : FontWeight.bold,
                                          fontSize: 14,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      timeStr,
                                      style: const TextStyle(fontSize: 11, color: AppColors.textLight),
                                    ),
                                  ],
                                ),
                                subtitle: Padding(
                                  padding: const EdgeInsets.only(top: 4.0),
                                  child: Text(
                                    notif.message,
                                    style: TextStyle(
                                      color: notif.isRead ? AppColors.textSecondary : AppColors.textPrimary,
                                      fontSize: 13,
                                      height: 1.3,
                                    ),
                                  ),
                                ),
                                trailing: IconButton(
                                  icon: const Icon(Icons.delete_outline, size: 18, color: Colors.grey),
                                  onPressed: () => notifier.deleteNotification(notif.id),
                                ),
                                onTap: () {
                                  // Mark as read
                                  if (!notif.isRead) {
                                    notifier.markAsRead(notif.id);
                                  }

                                  // Route if linked to a report
                                  if (notif.reportId != null) {
                                    context.push('/reports/${notif.reportId}');
                                  }
                                },
                              ),
                            ),
                          );
                        },
                      ),
      ),
    );
  }
}
