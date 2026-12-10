import 'package:get/get.dart';

import '../../../core/network/api_constants.dart';
import '../../../core/network/api_services.dart';

class ReviewRepository {
  ApiService get _api => Get.find<ApiService>();

  Future<void> submitReview({
    required String bookingId,
    required int stars,
    required List<String> tags,
    required String comment,
    required int serviceRating,
    required int salonRating,
  }) async {
    await _api.post(
      ApiConstants.reviewBooking(bookingId),
      data: {
        'stars': stars,
        'tags': tags,
        'comment': comment,
        'serviceRating': serviceRating,
        'salonRating': salonRating,
      },
    );
  }
}
