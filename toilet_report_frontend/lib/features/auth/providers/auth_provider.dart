import 'package:image_picker/image_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/storage/secure_storage.dart';
import '../data/auth_repository.dart';
import '../domain/user_model.dart';

enum AuthStatus { initial, loading, authenticated, unauthenticated, error }

class AuthState {
  final AuthStatus status;
  final User? user;
  final String? errorMessage;

  AuthState({
    required this.status,
    this.user,
    this.errorMessage,
  });

  factory AuthState.initial() => AuthState(status: AuthStatus.initial);

  AuthState copyWith({
    AuthStatus? status,
    User? user,
    String? errorMessage,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository _repository;
  final SecureStorage _secureStorage = SecureStorage.instance;

  AuthNotifier(this._repository) : super(AuthState.initial());

  Future<void> checkAuth() async {
    state = state.copyWith(status: AuthStatus.loading);
    try {
      final token = await _secureStorage.getToken();
      if (token == null || token.isEmpty) {
        state = state.copyWith(status: AuthStatus.unauthenticated);
        return;
      }
      final user = await _repository.getMe();
      state = state.copyWith(status: AuthStatus.authenticated, user: user);
    } catch (e) {
      await _secureStorage.deleteToken();
      state = state.copyWith(status: AuthStatus.unauthenticated, errorMessage: e.toString());
    }
  }

  Future<void> login(String email, String password, {String? fcmToken}) async {
    state = state.copyWith(status: AuthStatus.loading);
    try {
      final result = await _repository.login(email, password, fcmToken: fcmToken);
      final token = result['token'] as String;
      final user = User.fromJson(result['user'] as Map<String, dynamic>);
      
      await _secureStorage.saveToken(token);
      state = state.copyWith(status: AuthStatus.authenticated, user: user);
    } catch (e) {
      state = state.copyWith(status: AuthStatus.error, errorMessage: e.toString());
    }
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
    required String role,
    required String nimNip,
    String? phone,
  }) async {
    state = state.copyWith(status: AuthStatus.loading);
    try {
      final result = await _repository.register(
        name: name,
        email: email,
        password: password,
        passwordConfirmation: passwordConfirmation,
        role: role,
        nimNip: nimNip,
        phone: phone,
      );
      final token = result['token'] as String;
      final user = User.fromJson(result['user'] as Map<String, dynamic>);

      await _secureStorage.saveToken(token);
      state = state.copyWith(status: AuthStatus.authenticated, user: user);
    } catch (e) {
      state = state.copyWith(status: AuthStatus.error, errorMessage: e.toString());
    }
  }

  Future<void> logout() async {
    try {
      await _repository.logout();
    } catch (_) {
      // Proceed with local logout even if server request fails
    } finally {
      await _secureStorage.deleteToken();
      state = AuthState(status: AuthStatus.unauthenticated);
    }
  }

  Future<void> updateProfile({
    required String name,
    required String nimNip,
    String? phone,
    String? fcmToken,
  }) async {
    if (state.user == null) return;
    try {
      final updatedUser = await _repository.updateProfile(
        name: name,
        nimNip: nimNip,
        phone: phone,
        fcmToken: fcmToken,
      );
      state = state.copyWith(user: updatedUser);
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
      rethrow;
    }
  }

  Future<void> uploadAvatar(XFile avatarFile) async {
    if (state.user == null) return;
    try {
      final updatedUser = await _repository.uploadAvatar(avatarFile);
      state = state.copyWith(user: updatedUser);
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
      rethrow;
    }
  }
}

// Providers
final Provider<DioClient> dioClientProvider = Provider<DioClient>((ref) {
  return DioClient(
    onUnauthorized: () {
      ref.read(authProvider.notifier).logout();
    },
  );
});

final Provider<AuthRepository> authRepositoryProvider = Provider<AuthRepository>((ref) {
  final client = ref.read(dioClientProvider);
  return AuthRepository(client);
});

final StateNotifierProvider<AuthNotifier, AuthState> authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final repository = ref.read(authRepositoryProvider);
  return AuthNotifier(repository);
});
