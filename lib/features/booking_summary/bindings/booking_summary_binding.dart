import 'package:get/get.dart';

import '../controllers/booking_summary_controller.dart';
import '../repository/booking_summary_repository.dart';

class BookingSummaryBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<BookingSummaryRepository>(() => BookingSummaryRepository());
    Get.lazyPut<BookingSummaryController>(
      () => BookingSummaryController(Get.find<BookingSummaryRepository>()),
      fenix: true,
    );
  }
}
