import 'package:image_picker/image_picker.dart';
import 'package:dio/dio.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/utils/file_helpers.dart';
import '../domain/user_model.dart';

class AuthRepository {
  final DioClient _client;

  AuthRepository(this._client);

  Future<Map<String, dynamic>> login(String email, String password, {String? fcmToken}) async {
    final payload = {
      'email': email,
      'password': password,
    };
    if (fcmToken != null) {
      payload['fcm_token'] = fcmToken;
    }
    final response = await _client.post(ApiConstants.login, data: payload);
    return response.data['data'] as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
    required String role,
    required String nimNip,
    String? phone,
  }) async {
    final response = await _client.post(ApiConstants.register, data: {
      'name': name,
      'email': email,
      'password': password,
      'password_confirmation': passwordConfirmation,
      'role': role,
      'nim_nip': nimNip,
      'phone': phone,
    });
    return response.data['data'] as Map<String, dynamic>;
  }

  Future<void> logout() async {
    await _client.post(ApiConstants.logout);
  }

  Future<User> getMe() async {
    final response = await _client.get(ApiConstants.me);
    return User.fromJson(response.data['data'] as Map<String, dynamic>);
  }

  Future<User> updateProfile({
    required String name,
    required String nimNip,
    String? phone,
    String? fcmToken,
  }) async {
    final response = await _client.put(ApiConstants.profile, data: {
      'name': name,
      'nim_nip': nimNip,
      'phone': phone,
      'fcm_token': ?fcmToken,
    });
    return User.fromJson(response.data['data'] as Map<String, dynamic>);
  }

  Future<void> changePassword({
    required String currentPassword,
    required String password,
    required String passwordConfirmation,
  }) async {
    await _client.post(ApiConstants.changePassword, data: {
      'current_password': currentPassword,
      'password': password,
      'password_confirmation': passwordConfirmation,
    });
  }

  Future<User> uploadAvatar(XFile avatarFile) async {
    final formData = FormData.fromMap({
      'avatar': await multipartFileFromXFile(avatarFile),
    });

    final response = await _client.post(
      ApiConstants.uploadAvatar,
      data: formData,
    );

    return User.fromJson(response.data['data'] as Map<String, dynamic>);
  }

  // Admin User Management CRUD
  Future<List<User>> getUsers({String? search}) async {
    final queryParams = <String, dynamic>{};
    if (search != null && search.isNotEmpty) {
      queryParams['search'] = search;
    }
    final response = await _client.get(ApiConstants.adminUsers, queryParameters: queryParams);
    final rawList = response.data['data'] as List;
    return rawList.map((u) => User.fromJson(u)).toList();
  }

  Future<User> getUser(int id) async {
    final response = await _client.get(ApiConstants.adminUserDetail(id));
    return User.fromJson(response.data['data'] as Map<String, dynamic>);
  }

  Future<User> createUser({
    required String name,
    required String email,
    required String password,
    required String role,
    String? nimNip,
    String? phone,
  }) async {
    final response = await _client.post(ApiConstants.adminUsers, data: {
      'name': name,
      'email': email,
      'password': password,
      'role': role,
      'nim_nip': ?nimNip,
      'phone': ?phone,
    });
    return User.fromJson(response.data['data'] as Map<String, dynamic>);
  }

  Future<User> updateUser(int id, {
    String? name,
    String? email,
    String? password,
    String? role,
    String? nimNip,
    String? phone,
    bool? isActive,
  }) async {
    final payload = <String, dynamic>{};
    if (name != null) payload['name'] = name;
    if (email != null) payload['email'] = email;
    if (password != null && password.isNotEmpty) payload['password'] = password;
    if (role != null) payload['role'] = role;
    if (nimNip != null) payload['nim_nip'] = nimNip;
    if (phone != null) payload['phone'] = phone;
    if (isActive != null) payload['is_active'] = isActive;

    final response = await _client.put(ApiConstants.adminUserDetail(id), data: payload);
    return User.fromJson(response.data['data'] as Map<String, dynamic>);
  }

  Future<void> deleteUser(int id) async {
    await _client.delete(ApiConstants.adminUserDetail(id));
  }

  Future<User> toggleUserActive(int id) async {
    final response = await _client.patch(ApiConstants.toggleUserActive(id));
    return User.fromJson(response.data['data'] as Map<String, dynamic>);
  }
}
