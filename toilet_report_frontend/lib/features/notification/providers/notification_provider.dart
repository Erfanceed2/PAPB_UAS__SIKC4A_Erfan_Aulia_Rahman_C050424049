import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/network/dio_client.dart';
import '../../auth/providers/auth_provider.dart';
import '../domain/notification_model.dart';

class NotificationState {
  final List<NotificationModel> notifications;
  final int unreadCount;
  final bool isLoading;
  final String? errorMessage;

  NotificationState({
    required this.notifications,
    required this.unreadCount,
    this.isLoading = false,
    this.errorMessage,
  });

  factory NotificationState.initial() => NotificationState(
        notifications: [],
        unreadCount: 0,
      );

  NotificationState copyWith({
    List<NotificationModel>? notifications,
    int? unreadCount,
    bool? isLoading,
    String? errorMessage,
  }) {
    return NotificationState(
      notifications: notifications ?? this.notifications,
      unreadCount: unreadCount ?? this.unreadCount,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

class NotificationNotifier extends StateNotifier<NotificationState> {
  final DioClient _client;

  NotificationNotifier(this._client) : super(NotificationState.initial());

  Future<void> fetchNotifications() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final response = await _client.get(ApiConstants.notifications);
      final rawList = response.data['data'] as List;
      final list = rawList.map((n) => NotificationModel.fromJson(n)).toList();

      final countResponse = await _client.get(ApiConstants.unreadNotificationsCount);
      final count = countResponse.data['data']['unread_count'] as int? ?? 0;

      state = state.copyWith(notifications: list, unreadCount: count, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  Future<void> markAsRead(int id) async {
    try {
      await _client.patch(ApiConstants.markNotificationRead(id));
      
      final updatedList = state.notifications.map((n) {
        if (n.id == id) {
          return NotificationModel(
            id: n.id,
            userId: n.userId,
            reportId: n.reportId,
            type: n.type,
            title: n.title,
            message: n.message,
            isRead: true,
            readAt: DateTime.now(),
            createdAt: n.createdAt,
          );
        }
        return n;
      }).toList();
      final newUnread = (state.unreadCount - 1).clamp(0, 999);
      state = state.copyWith(notifications: updatedList, unreadCount: newUnread);
    } catch (_) {}
  }

  Future<void> markAllAsRead() async {
    try {
      await _client.post(ApiConstants.readAllNotifications);
      final updatedList = state.notifications.map((n) {
        return NotificationModel(
          id: n.id,
          userId: n.userId,
          reportId: n.reportId,
          type: n.type,
          title: n.title,
          message: n.message,
          isRead: true,
          readAt: DateTime.now(),
          createdAt: n.createdAt,
        );
      }).toList();
      state = state.copyWith(notifications: updatedList, unreadCount: 0);
    } catch (_) {}
  }

  Future<void> deleteNotification(int id) async {
    try {
      await _client.delete(ApiConstants.deleteNotification(id));
      
      final index = state.notifications.indexWhere((n) => n.id == id);
      if (index == -1) return;
      
      final itemToDelete = state.notifications[index];
      final updatedList = state.notifications.where((n) => n.id != id).toList();
      final newUnread = itemToDelete.isRead ? state.unreadCount : (state.unreadCount - 1).clamp(0, 999);
      
      state = state.copyWith(notifications: updatedList, unreadCount: newUnread);
    } catch (_) {}
  }
}

// Provider
final notificationProvider = StateNotifierProvider<NotificationNotifier, NotificationState>((ref) {
  final client = ref.read(dioClientProvider);
  return NotificationNotifier(client);
});
