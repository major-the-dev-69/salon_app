import 'package:get/get.dart';

import '../../../base/base_controller.dart';
import '../models/booking_model.dart';
import '../repository/bookings_repository.dart';

class BookingsController extends BaseController {
  BookingsController(this._repo);
  final BookingsRepository _repo;

  final bookings = <BookingModel>[].obs;
  final selectedTab = 0.obs;

  @override
  void onInit() {
    super.onInit();
    fetchBookings();
  }

  Future<void> fetchBookings() async {
    await safeCall(() async {
      bookings.assignAll(await _repo.getBookings(status: selectedTab.value));
    });
  }

  void changeTab(int index) {
    selectedTab.value = index;
    fetchBookings();
  }

  Future<void> cancelBooking(String id) async {
    await safeCall(() async {
      await _repo.cancelBooking(id);
      await fetchBookings();
    });
  }
}
