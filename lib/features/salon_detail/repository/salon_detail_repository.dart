import 'package:get/get.dart';

import '../../../core/network/api_constants.dart';
import '../../../core/network/api_services.dart';
import '../../services/models/service_model.dart';
import '../models/salon_model.dart';

class SalonDetailRepository {
  ApiService get _api => Get.find<ApiService>();

  Future<SalonModel> getSalon(String id) async {
    final data = await _api.get(ApiConstants.salonDetail(id));
    return SalonModel.fromJson(Map<String, dynamic>.from(data as Map));
  }

  Future<List<ServiceModel>> getServices(String id) async {
    final data = await _api.get(ApiConstants.salonServices(id));
    return (data as List<dynamic>? ?? [])
        .map((e) => ServiceModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }
}
