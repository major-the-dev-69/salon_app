import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';

import '../app/app_routes.dart';
import '../core/config/app_enums.dart';
import '../features/auth/models/user_model.dart';
import 'storage_service.dart';

class SessionService extends GetxService {
  static const _accessTokenKey = 'access_token';
  static const _refreshTokenKey = 'refresh_token';
  static const _userKey = 'current_user';

  final FlutterSecureStorage _secure = const FlutterSecureStorage();
  StorageService get _storage => Get.find<StorageService>();

  final Rx<UserModel?> currentUser = Rx<UserModel?>(null);
  final RxString _accessToken = ''.obs;
  final RxString _refreshToken = ''.obs;

  String get accessToken => _accessToken.value;
  String get refreshToken => _refreshToken.value;
  bool get isLoggedIn => _accessToken.value.isNotEmpty;
  UserRole get role => currentUser.value?.role ?? UserRole.customer;

  Future<SessionService> init() async {
    _accessToken.value = await _secure.read(key: _accessTokenKey) ?? '';
    _refreshToken.value = await _secure.read(key: _refreshTokenKey) ?? '';

    final userRaw = _storage.read<String>(_userKey);
    if (userRaw != null && userRaw.isNotEmpty) {
      try {
        final decoded = jsonDecode(userRaw);
        if (decoded is Map<String, dynamic>) {
          currentUser.value = UserModel.fromJson(decoded);
        }
      } catch (_) {
        await _storage.remove(_userKey);
      }
    }
    return this;
  }

  Future<void> saveSession({
    required String accessToken,
    required String refreshToken,
    required UserModel user,
  }) async {
    _accessToken.value = accessToken;
    _refreshToken.value = refreshToken;
    currentUser.value = user;

    await _secure.write(key: _accessTokenKey, value: accessToken);
    await _secure.write(key: _refreshTokenKey, value: refreshToken);
    await _storage.write(_userKey, jsonEncode(user.toJson()));
  }

  Future<void> updateUser(UserModel user) async {
    currentUser.value = user;
    await _storage.write(_userKey, jsonEncode(user.toJson()));
  }

  Future<void> updateTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    _accessToken.value = accessToken;
    _refreshToken.value = refreshToken;
    await _secure.write(key: _accessTokenKey, value: accessToken);
    await _secure.write(key: _refreshTokenKey, value: refreshToken);
  }

  Future<void> logout({bool navigateToLogin = true}) async {
    _accessToken.value = '';
    _refreshToken.value = '';
    currentUser.value = null;

    await _secure.delete(key: _accessTokenKey);
    await _secure.delete(key: _refreshTokenKey);
    await _storage.remove(_userKey);

    if (navigateToLogin && Get.currentRoute != AppRoutes.login) {
      Get.offAllNamed(AppRoutes.login);
    }
  }
}
