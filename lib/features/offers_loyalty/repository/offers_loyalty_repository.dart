import 'package:get/get.dart';

import '../../../core/network/api_constants.dart';
import '../../../core/network/api_services.dart';
import '../models/package_model.dart';

class OffersLoyaltyRepository {
  ApiService get _api => Get.find<ApiService>();

  Future<List<OfferModel>> getOffers() async {
    final data = await _api.get(ApiConstants.offers);
    return (data as List<dynamic>? ?? [])
        .map((e) => OfferModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<int> getLoyaltyPoints() async {
    final data = await _api.get(ApiConstants.loyalty);
    if (data is Map<String, dynamic>) {
      return (data['points'] as num?)?.toInt() ?? 0;
    }
    return 0;
  }
}
