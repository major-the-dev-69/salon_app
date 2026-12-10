import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/app_routes.dart';
import '../../../base/base_controller.dart';
import '../../../components/app_snack_bar.dart';
import '../../../core/utils/app_validators.dart';
import '../repository/service_completion_repository.dart';

class ServiceCompletionController extends BaseController {
  ServiceCompletionController(this._repo);
  final ServiceCompletionRepository _repo;

  final otpController = TextEditingController();
  late final String bookingId;

  @override
  void onInit() {
    super.onInit();
    bookingId = Get.arguments?.toString() ?? '';
  }

  Future<void> verifyQr(String token) async {
    await safeCall(() async {
      await _repo.verifyEnd(bookingId: bookingId, qrToken: token);
      Get.offNamed(AppRoutes.payment, arguments: bookingId);
    });
  }

  Future<void> verifyOtp() async {
    final err = AppValidators.otp(otpController.text);
    if (err != null) {
      AppSnackBar.error(err);
      return;
    }
    await safeCall(() async {
      await _repo.verifyEnd(
        bookingId: bookingId,
        otp: otpController.text.trim(),
      );
      Get.offNamed(AppRoutes.payment, arguments: bookingId);
    });
  }

  @override
  void onClose() {
    otpController.dispose();
    super.onClose();
  }
}
