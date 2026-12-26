import 'package:get/get.dart';

import '../controllers/service_detail_controller.dart';
import '../repository/service_detail_repository.dart';

class ServiceDetailBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ServiceDetailRepository>(
      () => ServiceDetailRepository(),
      fenix: true,
    );
    Get.lazyPut<ServiceDetailController>(
      () => ServiceDetailController(Get.find<ServiceDetailRepository>()),
      fenix: true,
    );
  }
}
