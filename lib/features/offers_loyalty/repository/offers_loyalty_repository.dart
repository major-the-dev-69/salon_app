// ignore_for_file: unused_import, unused_element

import 'package:get/get.dart';

import '../../../core/network/api_constants.dart';
import '../../../core/network/api_services.dart';
import '../models/package_model.dart';

class OffersLoyaltyRepository {
  ApiService get _api => Get.find<ApiService>();

  Future<List<OfferModel>> getOffers() async {
    // final data = await _api.get(ApiConstants.offers);
    // return (data as List<dynamic>? ?? [])
    //     .map((e) => OfferModel.fromJson(Map<String, dynamic>.from(e)))
    //     .toList();
    await Future<void>.delayed(const Duration(milliseconds: 200));
    return const [
      OfferModel(
        id: 'off_1',
        code: 'GLOW20',
        title: '20% Off First Bridal & Spa Ritual',
        description: 'Valid on salon & home appointments above ₹1,499.',
        discountPercent: 20,
      ),
      OfferModel(
        id: 'off_2',
        code: 'CROWN15',
        title: 'Flat 15% Off Balayage & Gloss',
        description: 'Includes complimentary Moroccan argan conditioning.',
        discountPercent: 15,
      ),
      OfferModel(
        id: 'off_3',
        code: 'WEEKEND25',
        title: '25% Off Luxury Nail & Care',
        description: 'Valid Friday to Sunday on gel manicure & nail art.',
        discountPercent: 25,
      ),
    ];
  }

  Future<int> getLoyaltyPoints() async {
    // final data = await _api.get(ApiConstants.loyalty);
    // if (data is Map<String, dynamic>) {
    //   return (data['points'] as num?)?.toInt() ?? 0;
    // }
    // return 0;
    await Future<void>.delayed(const Duration(milliseconds: 150));
    return 1250;
  }
}
