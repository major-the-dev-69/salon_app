import 'package:get/get.dart';

import '../../../core/network/api_constants.dart';
import '../../../core/network/api_services.dart';
import '../models/hairstyle_model.dart';

class HairstyleGalleryRepository {
  ApiService get _api => Get.find<ApiService>();

  Future<List<HairstyleModel>> getHairstyles(String salonId) async {
    final data = await _api.get(ApiConstants.salonHairstyles(salonId));
    return (data as List<dynamic>? ?? [])
        .map((e) => HairstyleModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }
}
