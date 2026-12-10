import 'package:get/get.dart';

import '../controllers/arrival_verification_controller.dart';
import '../repository/arrival_verification_repository.dart';

class ArrivalVerificationBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ArrivalVerificationRepository>(
      () => ArrivalVerificationRepository(),
    );
    Get.lazyPut<ArrivalVerificationController>(
      () => ArrivalVerificationController(
        Get.find<ArrivalVerificationRepository>(),
      ),
      fenix: true,
    );
  }
}
