import 'package:get/get.dart';

import '../controllers/service_completion_controller.dart';
import '../repository/service_completion_repository.dart';

class ServiceCompletionBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ServiceCompletionRepository>(
      () => ServiceCompletionRepository(),
    );
    Get.lazyPut<ServiceCompletionController>(
      () =>
          ServiceCompletionController(Get.find<ServiceCompletionRepository>()),
      fenix: true,
    );
  }
}
