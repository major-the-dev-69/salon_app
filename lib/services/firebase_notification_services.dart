import 'package:get/get.dart';

import '../app/app_routes.dart';

class FirebaseNotificationService extends GetxService {
  final RxString fcmToken = ''.obs;

  Future<FirebaseNotificationService> init() async {
    // Initialize FCM & local notifications when Firebase config is added.
    return this;
  }

  void handleNotificationTap(String? type, Map<String, dynamic> data) {
    final bookingId = data['bookingId']?.toString();
    switch (type) {
      case 'booking_accepted':
      case 'worker_on_the_way':
        Get.toNamed(AppRoutes.tracking, arguments: bookingId);
        break;
      case 'worker_arrived':
        Get.toNamed(AppRoutes.arrivalVerify, arguments: bookingId);
        break;
      case 'service_started':
        Get.toNamed(AppRoutes.inProgress, arguments: bookingId);
        break;
      case 'service_completed':
        Get.toNamed(AppRoutes.review, arguments: bookingId);
        break;
      case 'promo':
        Get.toNamed(AppRoutes.offers);
        break;
      default:
        break;
    }
  }
}
