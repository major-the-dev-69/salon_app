import 'package:get/get.dart';

import '../../../core/network/api_constants.dart';
import '../../../core/network/api_services.dart';

class ServiceCompletionRepository {
  ApiService get _api => Get.find<ApiService>();

  Future<void> verifyEnd({
    required String bookingId,
    String? qrToken,
    String? otp,
  }) async {
    await _api.post(
      ApiConstants.verifyEndQr(bookingId),
      data: {
        'qrToken': ?qrToken,
        'otp': ?otp,
      },
    );
  }
}
