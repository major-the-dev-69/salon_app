import 'package:get/get.dart';

import '../controllers/review_controller.dart';
import '../repository/review_repository.dart';

class ReviewBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ReviewRepository>(() => ReviewRepository());
    Get.lazyPut<ReviewController>(
      () => ReviewController(Get.find<ReviewRepository>()),
      fenix: true,
    );
  }
}
