import 'package:get/get.dart';

import '../../../core/network/api_constants.dart';
import '../../../core/network/api_services.dart';
import '../../salon_detail/models/salon_model.dart';

class SalonListRepository {
  ApiService get _api => Get.find<ApiService>();

  Future<List<SalonModel>> getSalons({
    bool? homeServiceOnly,
    String? sortBy,
  }) async {
    final data = await _api.get(
      ApiConstants.salons,
      queryParameters: {
        if (homeServiceOnly == true) 'homeService': true,
        'sort': ?sortBy,
      },
    );
    return (data as List<dynamic>? ?? [])
        .map((e) => SalonModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }
}
