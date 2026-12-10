import 'package:get/get.dart';

import '../../../base/base_controller.dart';
import '../../bookings/models/booking_model.dart';

class BookingConfirmedController extends BaseController {
  final booking = Rxn<BookingModel>();

  @override
  void onInit() {
    super.onInit();
    if (Get.arguments is BookingModel) {
      booking.value = Get.arguments as BookingModel;
    }
  }
}
