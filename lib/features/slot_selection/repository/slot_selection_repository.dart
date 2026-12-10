import 'package:get/get.dart';

import '../../../core/network/api_constants.dart';
import '../../../core/network/api_services.dart';
import '../models/worker_model.dart';

class SlotSelectionRepository {
  ApiService get _api => Get.find<ApiService>();

  Future<List<String>> getSlots({
    required String salonId,
    required String date,
    required List<String> serviceIds,
    String? workerId,
  }) async {
    final data = await _api.get(
      ApiConstants.slots,
      queryParameters: {
        'salonId': salonId,
        'date': date,
        'serviceIds': serviceIds.join(','),
        'workerId': ?workerId,
      },
    );
    return (data as List<dynamic>? ?? []).map((e) => e.toString()).toList();
  }

  Future<List<WorkerModel>> getWorkers(String salonId) async {
    final data = await _api.get(ApiConstants.salonWorkers(salonId));
    return (data as List<dynamic>? ?? [])
        .map((e) => WorkerModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }
}
