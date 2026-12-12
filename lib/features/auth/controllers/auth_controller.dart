import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/app_routes.dart';
import '../../../base/base_controller.dart';
import '../../../components/app_snack_bar.dart';
import '../../../core/config/app_enums.dart';
import '../../../core/utils/app_validators.dart';
import '../../../services/location_service.dart';
import '../../../services/session_service.dart';
import '../models/user_model.dart';
import '../repository/auth_repository.dart';

class AuthController extends BaseController {
  AuthController(this._repo);
  final AuthRepository _repo;

  final phoneController = TextEditingController();
  final otpController = TextEditingController();
  final nameController = TextEditingController();

  final selectedGender = Gender.women.obs;
  final isNewUser = false.obs;

  Future<void> sendOtp() async {
    /* final error = AppValidators.phone(phoneController.text);
    if (error != null) {
      AppSnackBar.error(error);
      return;
    }

    final ok = await safeCall(() async {
      await _repo.sendOtp(phoneController.text.trim());
      return true;
    });
    if (ok == true) {
      
    } */
    await Future.delayed(const Duration(seconds: 3));
    Get.toNamed(AppRoutes.otp);
  }

  Future<void> verifyOtp() async {
    final error = AppValidators.otp(otpController.text);
    if (error != null) {
      AppSnackBar.error(error);
      return;
    }

    await safeCall(() async {
      /* final res = await _repo.verifyOtp(
        phone: phoneController.text.trim(),
        otp: otpController.text.trim(),
      );
      final user = UserModel.fromJson(
        Map<String, dynamic>.from(res['user'] ?? {}),
      );
      await Get.find<SessionService>().saveSession(
        accessToken: res['accessToken']?.toString() ?? '',
        refreshToken: res['refreshToken']?.toString() ?? '',
        user: user,
      );
      await Get.find<LocationService>().ensurePermission();

      if (user.name.isEmpty) {
        isNewUser.value = true;
      } else {
        Get.offAllNamed(AppRoutes.main);
      } */
      await Future.delayed(const Duration(seconds: 3));
      Get.offAllNamed(AppRoutes.main);
    });
  }

  Future<void> completeProfile() async {
    final error = AppValidators.requiredField(
      nameController.text,
      fieldName: 'full_name'.tr,
    );
    if (error != null) {
      AppSnackBar.error(error);
      return;
    }

    await safeCall(() async {
      final updated = await _repo.updateProfile(
        name: nameController.text.trim(),
        gender: selectedGender.value,
      );
      await Get.find<SessionService>().updateUser(updated);
      Get.offAllNamed(AppRoutes.main);
    });
  }

  @override
  void onClose() {
    phoneController.dispose();
    otpController.dispose();
    nameController.dispose();
    super.onClose();
  }
}
