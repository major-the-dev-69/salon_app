import 'package:get/get.dart';

import '../../../app/app_routes.dart';
import '../../../base/base_controller.dart';
import '../../../core/config/app_enums.dart';
import '../../address/models/address_model.dart';
import '../../cart/controllers/cart_controller.dart';
import '../../slot_selection/models/worker_model.dart';
import '../repository/booking_summary_repository.dart';

class BookingSummaryController extends BaseController {
  BookingSummaryController(this._repo);
  final BookingSummaryRepository _repo;

  final paymentMode = PaymentMode.upi.obs;

  AddressModel? address;
  DateTime date = DateTime.now();
  String slot = '';
  WorkerModel? worker;
  String instructions = '';

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is Map<String, dynamic>) {
      address = args['address'] as AddressModel?;
      date = args['date'] as DateTime? ?? DateTime.now();
      slot = args['slot']?.toString() ?? '';
      worker = args['worker'] as WorkerModel?;
      instructions = args['instructions']?.toString() ?? '';
    }
  }

  Future<void> confirmBooking() async {
    final cart = Get.find<CartController>();
    await safeCall(() async {
      final booking = await _repo.createBooking({
        'salonId': cart.cartSalonId.value,
        'orderType': cart.orderType.value.name,
        'serviceIds': cart.items.map((e) => e.service.id).toList(),
        'addressId': address?.id,
        'slotStart': date.toIso8601String(),
        'slot': slot,
        'workerId': worker?.id,
        'paymentMode': paymentMode.value.name,
        'instructions': instructions,
        'couponCode': cart.couponCode.value,
      });
      cart.clearCart();
      Get.offAllNamed(AppRoutes.confirmed, arguments: booking);
    });
  }
}
