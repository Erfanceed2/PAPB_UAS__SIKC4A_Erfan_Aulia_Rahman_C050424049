class AppException implements Exception {
  final String message;
  final int? statusCode;

  AppException(this.message, [this.statusCode]);

  @override
  String toString() => message;
}

class NetworkException extends AppException {
  NetworkException([String? message]) : super(message ?? 'Koneksi internet bermasalah');
}

class ServerException extends AppException {
  ServerException(super.message, [super.statusCode]);
}

class AuthException extends AppException {
  AuthException(String message) : super(message, 401);
}
