class ApiConstants {
  // Base endpoints
  static const String devBaseUrl = 'http://10.0.2.2:8000/api/v1'; // Android emulator access to localhost
  static const String defaultBaseUrl = 'http://localhost:8000/api/v1'; // General localhost / iOS simulator

  static String baseUrl = defaultBaseUrl;

  // Auth endpoints
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String logout = '/auth/logout';
  static const String me = '/auth/me';
  static const String profile = '/auth/profile';
  static const String changePassword = '/auth/change-password';
  static const String uploadAvatar = '/auth/avatar';

  // Toilet endpoints
  static const String toilets = '/toilets';
  static String toiletDetail(int id) => '/toilets/$id';
  static String toiletReports(int id) => '/toilets/$id/reports';
  static String updateToiletCondition(int id) => '/toilets/$id/condition';
  static String uploadToiletPhoto(int id) => '/toilets/$id/photo';

  // Report endpoints
  static const String reports = '/reports';
  static const String myReports = '/reports/my';
  static const String reportHistory = '/reports/history';
  static String reportDetail(int id) => '/reports/$id';
  static String reportPhotos(int id) => '/reports/$id/photos';
  static String updateReportStatus(int id) => '/reports/$id/status';

  // Categories
  static const String categories = '/categories';
  static String categoryDetail(int id) => '/categories/$id';

  // Notifications
  static const String notifications = '/notifications';
  static const String unreadNotificationsCount = '/notifications/unread-count';
  static const String readAllNotifications = '/notifications/read-all';
  static String markNotificationRead(int id) => '/notifications/$id/read';
  static String deleteNotification(int id) => '/notifications/$id';

  // Dashboards
  static const String adminDashboard = '/dashboard/admin';
  static const String petugasDashboard = '/dashboard/petugas';
  static const String mahasiswaDashboard = '/dashboard/mahasiswa';
  static const String dosenDashboard = '/dashboard/dosen';

  // Admin User Management
  static const String adminUsers = '/admin/users';
  static String adminUserDetail(int id) => '/admin/users/$id';
  static String toggleUserActive(int id) => '/admin/users/$id/toggle';
  static String usersByRole(String role) => '/admin/users/by-role/$role';

  // Statistics
  static const String statsReports = '/statistics/reports';
  static const String statsToilets = '/statistics/toilets';
  static const String statsPerformance = '/statistics/performance';
  static const String exportReports = '/reports/export';
}
