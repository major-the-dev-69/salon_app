import 'package:get/get.dart';

import '../../../core/config/app_config.dart';
import '../../bookings/bindings/bookings_binding.dart';
import '../../cart/bindings/cart_binding.dart';
import '../../offers_loyalty/bindings/offers_loyalty_binding.dart';
import '../../profile/bindings/profile_binding.dart';
import '../../services/bindings/services_binding.dart';
import '../controllers/home_controller.dart';
import '../repository/home_repository.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HomeRepository>(() => HomeRepository(), fenix: true);
    Get.lazyPut<HomeController>(
      () => AppConfig.isMultiSalon
          ? MultiSalonHomeController(Get.find<HomeRepository>())
          : SingleSalonHomeController(Get.find<HomeRepository>()),
      fenix: true,
    );

    CartBinding().dependencies();
    ServicesBinding().dependencies();
    BookingsBinding().dependencies();
    OffersLoyaltyBinding().dependencies();
    ProfileBinding().dependencies();
  }
}
