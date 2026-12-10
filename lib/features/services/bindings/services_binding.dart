import 'package:get/get.dart';

import '../controllers/services_controller.dart';
import '../repository/services_repository.dart';

class ServicesBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ServicesRepository>(() => ServicesRepository());
    Get.lazyPut<ServicesController>(
      () => ServicesController(Get.find<ServicesRepository>()),
      fenix: true,
    );
  }
}
