// ignore_for_file: unused_import, unused_element

import 'package:get/get.dart';

import '../../../core/config/app_enums.dart';
import '../../../core/network/api_constants.dart';
import '../../../core/network/api_services.dart';
import '../models/user_model.dart';

class AuthRepository {
  ApiService get _api => Get.find<ApiService>();

  Future<void> sendOtp(String phone) async {
    // await _api.post(ApiConstants.sendOtp, data: {'phone': phone});
    await Future<void>.delayed(const Duration(milliseconds: 500));
  }

  Future<Map<String, dynamic>> verifyOtp({
    required String phone,
    required String otp,
  }) async {
    // final data = await _api.post(
    //   ApiConstants.verifyOtp,
    //   data: {'phone': phone, 'otp': otp, 'role': UserRole.customer.name},
    // );
    // return Map<String, dynamic>.from(data as Map);
    await Future<void>.delayed(const Duration(milliseconds: 500));
    return {
      'accessToken': 'demo_access_token_$phone',
      'refreshToken': 'demo_refresh_token_$phone',
      'user': {
        'id': 'user_demo_1',
        'name': 'Aarav Sharma',
        'phone': phone,
        'photo':
            'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=500&q=80',
        'role': UserRole.customer.name,
        'gender': Gender.women.name,
      },
    };
  }

  Future<UserModel> updateProfile({
    required String name,
    required Gender gender,
  }) async {
    // final data = await _api.put(
    //   ApiConstants.profile,
    //   data: {'name': name, 'gender': gender.name},
    // );
    // return UserModel.fromJson(Map<String, dynamic>.from(data as Map));
    await Future<void>.delayed(const Duration(milliseconds: 400));
    return UserModel(
      id: 'user_demo_1',
      name: name,
      phone: '9876543210',
      photo:
          'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=500&q=80',
      role: UserRole.customer,
      gender: gender,
    );
  }
}
