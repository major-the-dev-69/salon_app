import 'package:get/get.dart';

import '../../../core/network/api_constants.dart';
import '../../../core/network/api_services.dart';
import '../../bookings/models/booking_model.dart';

class BookingSummaryRepository {
  ApiService get _api => Get.find<ApiService>();

  Future<BookingModel> createBooking(Map<String, dynamic> payload) async {
    final data = await _api.post(ApiConstants.bookings, data: payload);
    return BookingModel.fromJson(Map<String, dynamic>.from(data as Map));
  }
}
