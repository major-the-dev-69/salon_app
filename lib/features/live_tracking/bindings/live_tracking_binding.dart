import 'package:get/get.dart';

import '../controllers/live_tracking_controller.dart';
import '../repository/live_tracking_repository.dart';

class LiveTrackingBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<LiveTrackingRepository>(() => LiveTrackingRepository());
    Get.lazyPut<LiveTrackingController>(
      () => LiveTrackingController(Get.find<LiveTrackingRepository>()),
      fenix: true,
    );
  }
}
