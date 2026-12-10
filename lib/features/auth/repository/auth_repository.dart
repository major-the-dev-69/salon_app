import 'package:get/get.dart';

import '../../../core/config/app_enums.dart';
import '../../../core/network/api_constants.dart';
import '../../../core/network/api_services.dart';
import '../models/user_model.dart';

class AuthRepository {
  ApiService get _api => Get.find<ApiService>();

  Future<void> sendOtp(String phone) async {
    await _api.post(ApiConstants.sendOtp, data: {'phone': phone});
  }

  Future<Map<String, dynamic>> verifyOtp({
    required String phone,
    required String otp,
  }) async {
    final data = await _api.post(
      ApiConstants.verifyOtp,
      data: {'phone': phone, 'otp': otp, 'role': UserRole.customer.name},
    );
    return Map<String, dynamic>.from(data as Map);
  }

  Future<UserModel> updateProfile({
    required String name,
    required Gender gender,
  }) async {
    final data = await _api.put(
      ApiConstants.profile,
      data: {'name': name, 'gender': gender.name},
    );
    return UserModel.fromJson(Map<String, dynamic>.from(data as Map));
  }
}
