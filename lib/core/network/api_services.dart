import 'package:dio/dio.dart';
import 'package:get/get.dart' hide FormData, Response;

import '../error/app_exception.dart';
import '../error/validation_error_exception.dart';
import 'api_constants.dart';
import 'api_interceptor.dart';

class ApiService extends GetxService {
  late final Dio _dio;

  @override
  void onInit() {
    super.onInit();
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: ApiConstants.connectTimeout,
        receiveTimeout: ApiConstants.receiveTimeout,
        headers: const {'Accept': 'application/json'},
      ),
    );
    _dio.interceptors.add(ApiInterceptor(_dio));
  }

  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    return _execute(
      () => _dio.get(path, queryParameters: queryParameters),
    );
  }

  Future<dynamic> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
  }) async {
    return _execute(
      () => _dio.post(path, data: data, queryParameters: queryParameters),
    );
  }

  Future<dynamic> put(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
  }) async {
    return _execute(
      () => _dio.put(path, data: data, queryParameters: queryParameters),
    );
  }

  Future<dynamic> delete(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
  }) async {
    return _execute(
      () => _dio.delete(path, data: data, queryParameters: queryParameters),
    );
  }

  Future<dynamic> multipart(
    String path, {
    required FormData formData,
  }) async {
    return _execute(
      () => _dio.post(
        path,
        data: formData,
        options: Options(contentType: 'multipart/form-data'),
      ),
    );
  }

  Future<dynamic> _execute(Future<Response<dynamic>> Function() call) async {
    try {
      final response = await call();
      final body = response.data;
      if (body is Map<String, dynamic>) {
        if (body['success'] == false) {
          final errors = body['errors'];
          if (errors is Map<String, dynamic> && errors.isNotEmpty) {
            throw ValidationErrorException(
              validationErrors: errors,
              message: body['message']?.toString(),
            );
          }
          throw AppException(
            body['message']?.toString() ?? 'something_wrong'.tr,
            statusCode: response.statusCode,
          );
        }
        return body.containsKey('data') ? body['data'] : body;
      }
      return body;
    } on DioException catch (e) {
      throw _mapDioError(e);
    }
  }

  AppException _mapDioError(DioException e) {
    if (e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout) {
      return NetworkException('No internet connection');
    }

    final status = e.response?.statusCode;
    final data = e.response?.data;
    final msg = (data is Map<String, dynamic> ? data['message']?.toString() : null) ??
        e.message ??
        'something_wrong'.tr;

    if (status == 401) {
      return AuthException(msg, status);
    }
    if (status == 422 && data is Map<String, dynamic>) {
      final errors = data['errors'];
      if (errors is Map<String, dynamic>) {
        return ValidationErrorException(validationErrors: errors, message: msg);
      }
    }
    return ServerException(msg, status);
  }
}
