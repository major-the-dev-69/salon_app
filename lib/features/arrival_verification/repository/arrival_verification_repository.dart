import 'package:get/get.dart';

import '../../../core/network/api_constants.dart';
import '../../../core/network/api_services.dart';

class ArrivalVerificationRepository {
  ApiService get _api => Get.find<ApiService>();

  Future<void> verifyStart({
    required String bookingId,
    String? qrToken,
    String? otp,
    required double lat,
    required double lng,
  }) async {
    await _api.post(
      ApiConstants.verifyStartQr(bookingId),
      data: {'qrToken': ?qrToken, 'otp': ?otp, 'lat': lat, 'lng': lng},
    );
  }
}
