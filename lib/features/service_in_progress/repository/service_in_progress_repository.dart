import 'package:get/get.dart';

import '../../../core/network/api_constants.dart';
import '../../../core/network/api_services.dart';

class ServiceInProgressRepository {
  ApiService get _api => Get.find<ApiService>();

  Future<void> respondExtraService({
    required String bookingId,
    required String requestId,
    required bool approve,
  }) async {
    await _api.post(
      ApiConstants.respondExtraService(bookingId),
      data: {'requestId': requestId, 'approve': approve},
    );
  }
}
