import 'package:get/get.dart';

import '../../../app/app_routes.dart';
import '../../../base/base_controller.dart';
import '../../../core/config/app_enums.dart';
import '../repository/payment_repository.dart';

class PaymentController extends BaseController {
  PaymentController(this._repo);
  final PaymentRepository _repo;

  final selectedMode = PaymentMode.upi.obs;
  final tipAmount = 0.0.obs;
  late final String bookingId;

  @override
  void onInit() {
    super.onInit();
    bookingId = Get.arguments?.toString() ?? '';
  }

  Future<void> submitPayment() async {
    await safeCall(() async {
      await _repo.payBooking(
        bookingId: bookingId,
        mode: selectedMode.value,
        tip: tipAmount.value,
      );
      Get.offNamed(AppRoutes.review, arguments: bookingId);
    });
  }
}
