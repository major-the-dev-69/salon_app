import 'dart:async';

import 'package:get/get.dart';

import '../../../app/app_routes.dart';
import '../../../base/base_controller.dart';
import '../../../core/config/app_enums.dart';
import '../../bookings/models/booking_model.dart';
import '../repository/live_tracking_repository.dart';

class LiveTrackingController extends BaseController {
  LiveTrackingController(this._repo);
  final LiveTrackingRepository _repo;

  final booking = Rxn<BookingModel>();
  Timer? _pollTimer;
  String bookingId = '';

  @override
  void onInit() {
    super.onInit();
    bookingId = Get.arguments?.toString() ?? '';
    if (bookingId.isNotEmpty) {
      fetchStatus();
      _pollTimer = Timer.periodic(
        const Duration(seconds: 10),
        (_) => fetchStatus(silent: true),
      );
    }
  }

  Future<void> fetchStatus({bool silent = false}) async {
    await safeCall(
      () async {
        final b = await _repo.getBookingDetail(bookingId);
        booking.value = b;
        if (b.status == BookingStatus.arrived) {
          Get.toNamed(AppRoutes.arrivalVerify, arguments: b.id);
        } else if (b.status == BookingStatus.inProgress) {
          Get.offNamed(AppRoutes.inProgress, arguments: b.id);
        }
      },
      showLoader: !silent,
      showErrorSnack: !silent,
    );
  }

  @override
  void onClose() {
    _pollTimer?.cancel();
    super.onClose();
  }
}
