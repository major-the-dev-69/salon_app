import 'package:get/get.dart';

import '../controllers/salon_list_controller.dart';
import '../repository/salon_list_repository.dart';

class SalonListBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SalonListRepository>(() => SalonListRepository());
    Get.lazyPut<SalonListController>(
      () => SalonListController(Get.find<SalonListRepository>()),
      fenix: true,
    );
  }
}
