import 'package:get/get.dart';

import '../../../base/base_controller.dart';
import '../models/package_model.dart';
import '../repository/offers_loyalty_repository.dart';

class OffersLoyaltyController extends BaseController {
  OffersLoyaltyController(this._repo);
  final OffersLoyaltyRepository _repo;

  final offers = <OfferModel>[].obs;
  final loyaltyPoints = 0.obs;

  @override
  void onInit() {
    super.onInit();
    fetchOffersAndLoyalty();
  }

  Future<void> fetchOffersAndLoyalty() async {
    await safeCall(() async {
      offers.assignAll(await _repo.getOffers());
      loyaltyPoints.value = await _repo.getLoyaltyPoints();
    });
  }
}
