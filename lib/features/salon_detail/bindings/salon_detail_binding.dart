import 'package:get/get.dart';

import '../controllers/salon_detail_controller.dart';
import '../repository/salon_detail_repository.dart';

class SalonDetailBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SalonDetailRepository>(() => SalonDetailRepository());
    Get.lazyPut<SalonDetailController>(
      () => SalonDetailController(Get.find<SalonDetailRepository>()),
      fenix: true,
    );
  }
}
