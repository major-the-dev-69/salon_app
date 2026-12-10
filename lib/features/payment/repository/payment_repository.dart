import 'package:get/get.dart';

import '../../../core/config/app_enums.dart';
import '../../../core/network/api_constants.dart';
import '../../../core/network/api_services.dart';

class PaymentRepository {
  ApiService get _api => Get.find<ApiService>();

  Future<void> payBooking({
    required String bookingId,
    required PaymentMode mode,
    double tip = 0.0,
  }) async {
    await _api.post(
      ApiConstants.payBooking(bookingId),
      data: {'paymentMode': mode.name, 'tip': tip},
    );
  }
}
