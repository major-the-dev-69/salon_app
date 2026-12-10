class AppException implements Exception {
  AppException(this.message, {this.statusCode, this.code});

  final String message;
  final int? statusCode;
  final String? code;

  @override
  String toString() => message;
}

class NetworkException extends AppException {
  NetworkException([super.message = 'No internet connection']);
}

class AuthException extends AppException {
  AuthException([super.message = 'Unauthorized', int? statusCode])
      : super(statusCode: statusCode ?? 401);
}

class ServerException extends AppException {
  ServerException([super.message = 'Server error', int? statusCode])
      : super(statusCode: statusCode ?? 500);
}
