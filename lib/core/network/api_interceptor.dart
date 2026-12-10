import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart' hide Response;

import '../../services/session_service.dart';
import 'api_constants.dart';

class ApiInterceptor extends Interceptor {
  ApiInterceptor(this._dio);

  final Dio _dio;
  bool _isRefreshing = false;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final session = Get.isRegistered<SessionService>()
        ? Get.find<SessionService>()
        : null;

    options.headers['Accept'] = 'application/json';
    options.headers['Accept-Language'] = Get.locale?.languageCode ?? 'en';
    options.headers['X-App-Role'] = 'customer';

    final token = session?.accessToken ?? '';
    if (token.isNotEmpty) {
      options.headers['Authorization'] =
          token.startsWith('Bearer ') ? token : 'Bearer $token';
    }

    if (kDebugMode) {
      debugPrint('--> ${options.method} ${options.uri}');
    }
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if (kDebugMode) {
      debugPrint('<-- ${response.statusCode} ${response.requestOptions.uri}');
    }
    handler.next(response);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode == 401 &&
        !_isRefreshing &&
        err.requestOptions.path != ApiConstants.refreshToken) {
      final refreshed = await _tryRefreshToken();
      if (refreshed) {
        final session = Get.find<SessionService>();
        err.requestOptions.headers['Authorization'] =
            'Bearer ${session.accessToken}';
        try {
          final response = await _dio.fetch(err.requestOptions);
          return handler.resolve(response);
        } on DioException catch (e) {
          return handler.next(e);
        }
      } else if (Get.isRegistered<SessionService>()) {
        await Get.find<SessionService>().logout();
      }
    }

    if (kDebugMode) {
      debugPrint('ERROR[${err.response?.statusCode}] => ${err.message}');
    }
    handler.next(err);
  }

  Future<bool> _tryRefreshToken() async {
    if (!Get.isRegistered<SessionService>()) return false;
    final session = Get.find<SessionService>();
    final refresh = session.refreshToken;
    if (refresh.isEmpty) return false;

    _isRefreshing = true;
    try {
      final response = await _dio.post(
        ApiConstants.refreshToken,
        data: {'refreshToken': refresh},
      );
      final data = response.data;
      if (data is Map<String, dynamic> && data['success'] == true) {
        final payload = data['data'] as Map<String, dynamic>?;
        final newAccess = payload?['accessToken']?.toString() ?? '';
        final newRefresh = payload?['refreshToken']?.toString() ?? refresh;
        if (newAccess.isNotEmpty) {
          await session.updateTokens(
            accessToken: newAccess,
            refreshToken: newRefresh,
          );
          return true;
        }
      }
    } catch (_) {
      return false;
    } finally {
      _isRefreshing = false;
    }
    return false;
  }
}
