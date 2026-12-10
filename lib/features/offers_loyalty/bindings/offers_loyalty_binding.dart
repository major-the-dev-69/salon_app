import 'package:get/get.dart';

import '../controllers/offers_loyalty_controller.dart';
import '../repository/offers_loyalty_repository.dart';

class OffersLoyaltyBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<OffersLoyaltyRepository>(() => OffersLoyaltyRepository());
    Get.lazyPut<OffersLoyaltyController>(
      () => OffersLoyaltyController(Get.find<OffersLoyaltyRepository>()),
      fenix: true,
    );
  }
}
