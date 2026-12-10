import 'package:get/get.dart';

import '../controllers/bookings_controller.dart';
import '../repository/bookings_repository.dart';

class BookingsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<BookingsRepository>(() => BookingsRepository());
    Get.lazyPut<BookingsController>(
      () => BookingsController(Get.find<BookingsRepository>()),
      fenix: true,
    );
  }
}
