import 'package:get/get.dart';

import '../../../core/network/api_constants.dart';
import '../../../core/network/api_services.dart';
import '../models/booking_model.dart';

class BookingsRepository {
  ApiService get _api => Get.find<ApiService>();

  Future<List<BookingModel>> getBookings({required int status}) async {
    final statusMap = ['upcoming', 'ongoing', 'completed', 'cancelled'];
    final statusKey =
        status >= 0 && status < statusMap.length ? statusMap[status] : 'upcoming';
    final data = await _api.get(
      ApiConstants.bookings,
      queryParameters: {'status': statusKey},
    );
    return (data as List<dynamic>? ?? [])
        .map((e) => BookingModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<void> cancelBooking(String id) async {
    await _api.post(ApiConstants.cancelBooking(id));
  }
}
