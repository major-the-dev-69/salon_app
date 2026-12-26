import 'dart:async';

import 'package:get/get.dart';

import '../../../app/app_routes.dart';
import '../../../base/base_controller.dart';
import '../../../components/app_snack_bar.dart';
import '../../../core/config/app_enums.dart';
import '../../bookings/models/booking_model.dart';
import '../repository/live_tracking_repository.dart';

class LiveTrackingController extends BaseController {
  LiveTrackingController(this._repo);
  final LiveTrackingRepository _repo;

  final booking = Rxn<BookingModel>();
  final etaMinutes = 12.obs;
  final distanceKm = 2.4.obs;
  final routeProgress = 0.62.obs;

  Timer? _pollTimer;
  String bookingId = '';

  @override
  void onInit() {
    super.onInit();
    final arg = Get.arguments?.toString() ?? '';
    bookingId = arg.isNotEmpty ? arg : 'BKG_10293';
    fetchStatus();
    _pollTimer = Timer.periodic(
      const Duration(seconds: 15),
      (_) => fetchStatus(silent: true),
    );
  }

  Future<void> fetchStatus({bool silent = false}) async {
    await safeCall(
      () async {
        final b = await _repo.getBookingDetail(bookingId);
        booking.value = b;
        _syncEtaForStatus(b.status);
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

  void _syncEtaForStatus(BookingStatus status) {
    switch (status) {
      case BookingStatus.accepted:
        etaMinutes.value = 18;
        distanceKm.value = 3.8;
        routeProgress.value = 0.25;
        break;
      case BookingStatus.onTheWay:
        etaMinutes.value = 12;
        distanceKm.value = 2.4;
        routeProgress.value = 0.62;
        break;
      case BookingStatus.arrived:
        etaMinutes.value = 0;
        distanceKm.value = 0.0;
        routeProgress.value = 1.0;
        break;
      case BookingStatus.inProgress:
      case BookingStatus.completed:
        etaMinutes.value = 0;
        distanceKm.value = 0.0;
        routeProgress.value = 1.0;
        break;
      default:
        etaMinutes.value = 20;
        distanceKm.value = 4.2;
        routeProgress.value = 0.1;
    }
  }

  int get activeStepIndex {
    final s = booking.value?.status ?? BookingStatus.onTheWay;
    switch (s) {
      case BookingStatus.requested:
      case BookingStatus.accepted:
        return 0;
      case BookingStatus.onTheWay:
        return 1;
      case BookingStatus.arrived:
        return 2;
      case BookingStatus.inProgress:
        return 3;
      case BookingStatus.completed:
        return 4;
      default:
        return 0;
    }
  }

  bool get canModifyBooking {
    final s = booking.value?.status;
    return s == BookingStatus.requested ||
        s == BookingStatus.accepted ||
        s == BookingStatus.onTheWay;
  }

  void callWorker() => AppSnackBar.info('calling_masked_msg'.tr);

  void openChat() => AppSnackBar.info('chat_coming_soon'.tr);

  void shareTrip() => AppSnackBar.success('trip_shared_msg'.tr);

  void sendSosAlert() => AppSnackBar.error('sos_sent_msg'.tr);

  void rescheduleBooking() {
    AppSnackBar.info('reschedule_msg'.tr);
    Get.toNamed(AppRoutes.slot);
  }

  void cancelBooking() {
    AppSnackBar.warning('booking_cancelled_msg'.tr);
  }

  void openArrivalVerification() {
    Get.toNamed(
      AppRoutes.arrivalVerify,
      arguments: booking.value?.id ?? bookingId,
    );
  }

  @override
  void onClose() {
    _pollTimer?.cancel();
    super.onClose();
  }
}
