import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/api_constants.dart';
import '../../auth/providers/auth_provider.dart';

final dashboardStatsProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final authState = ref.watch(authProvider);
  final client = ref.read(dioClientProvider);

  if (authState.user == null) {
    return {};
  }

  final role = authState.user!.role.toLowerCase();
  String endpoint;

  if (role == 'admin') {
    endpoint = ApiConstants.adminDashboard;
  } else if (role == 'petugas') {
    endpoint = ApiConstants.petugasDashboard;
  } else if (role == 'dosen') {
    endpoint = ApiConstants.dosenDashboard;
  } else {
    endpoint = ApiConstants.mahasiswaDashboard;
  }

  final response = await client.get(endpoint);
  return response.data['data'] as Map<String, dynamic>;
});
