import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/app_routes.dart';
import '../../../base/base_controller.dart';
import '../../../components/app_snack_bar.dart';
import '../../../core/utils/app_validators.dart';
import '../../../services/location_service.dart';
import '../repository/arrival_verification_repository.dart';

class ArrivalVerificationController extends BaseController {
  ArrivalVerificationController(this._repo);
  final ArrivalVerificationRepository _repo;

  final otpController = TextEditingController();
  late final String bookingId;

  @override
  void onInit() {
    super.onInit();
    bookingId = Get.arguments?.toString() ?? '';
  }

  Future<void> verifyQr(String token) async {
    await safeCall(() async {
      final pos = await Get.find<LocationService>().getCurrentPosition();
      await _repo.verifyStart(
        bookingId: bookingId,
        qrToken: token,
        lat: pos?.latitude ?? 0.0,
        lng: pos?.longitude ?? 0.0,
      );
      Get.offNamed(AppRoutes.inProgress, arguments: bookingId);
    });
  }

  Future<void> verifyOtp() async {
    final err = AppValidators.otp(otpController.text);
    if (err != null) {
      AppSnackBar.error(err);
      return;
    }
    await safeCall(() async {
      final pos = await Get.find<LocationService>().getCurrentPosition();
      await _repo.verifyStart(
        bookingId: bookingId,
        otp: otpController.text.trim(),
        lat: pos?.latitude ?? 0.0,
        lng: pos?.longitude ?? 0.0,
      );
      Get.offNamed(AppRoutes.inProgress, arguments: bookingId);
    });
  }

  @override
  void onClose() {
    otpController.dispose();
    super.onClose();
  }
}
