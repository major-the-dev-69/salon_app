import 'package:get/get.dart';

import '../../../core/network/api_constants.dart';
import '../../../core/network/api_services.dart';
import '../../bookings/models/booking_model.dart';

class LiveTrackingRepository {
  ApiService get _api => Get.find<ApiService>();

  Future<BookingModel> getBookingDetail(String id) async {
    final data = await _api.get(ApiConstants.bookingDetail(id));
    return BookingModel.fromJson(Map<String, dynamic>.from(data as Map));
  }
}
