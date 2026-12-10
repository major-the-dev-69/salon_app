import 'package:get/get.dart';

import '../../../core/config/app_enums.dart';
import '../../../core/network/api_constants.dart';
import '../../../core/network/api_services.dart';
import '../models/category_model.dart';
import '../models/service_model.dart';

class ServicesRepository {
  ApiService get _api => Get.find<ApiService>();

  Future<List<CategoryModel>> getCategories(
    String salonId, {
    required Gender gender,
  }) async {
    final data = await _api.get(
      ApiConstants.salonCategories(salonId),
      queryParameters: {'gender': gender.name},
    );
    return (data as List<dynamic>? ?? [])
        .map((e) => CategoryModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<List<ServiceModel>> getServices(
    String salonId, {
    required Gender gender,
    required OrderType orderType,
  }) async {
    final data = await _api.get(
      ApiConstants.salonServices(salonId),
      queryParameters: {
        'gender': gender.name,
        'availability': orderType.name,
      },
    );
    return (data as List<dynamic>? ?? [])
        .map((e) => ServiceModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }
}
