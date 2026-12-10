import 'package:get/get.dart';

import '../controllers/service_in_progress_controller.dart';
import '../repository/service_in_progress_repository.dart';

class ServiceInProgressBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ServiceInProgressRepository>(
      () => ServiceInProgressRepository(),
    );
    Get.lazyPut<ServiceInProgressController>(
      () =>
          ServiceInProgressController(Get.find<ServiceInProgressRepository>()),
      fenix: true,
    );
  }
}
