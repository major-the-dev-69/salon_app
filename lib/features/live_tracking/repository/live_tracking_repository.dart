// ignore_for_file: unused_import, unused_element

import 'package:get/get.dart';

import '../../../core/config/app_enums.dart';
import '../../../core/network/api_constants.dart';
import '../../../core/network/api_services.dart';
import '../../address/models/address_model.dart';
import '../../bookings/models/booking_model.dart';
import '../../services/models/service_model.dart';
import '../../slot_selection/models/worker_model.dart';

class LiveTrackingRepository {
  ApiService get _api => Get.find<ApiService>();

  Future<BookingModel> getBookingDetail(String id) async {
    // final data = await _api.get(ApiConstants.bookingDetail(id));
    // return BookingModel.fromJson(Map<String, dynamic>.from(data as Map));
    await Future<void>.delayed(const Duration(milliseconds: 220));
    final resolvedId = id.isNotEmpty ? id : 'BKG_10293';
    return BookingModel(
      id: resolvedId,
      salonId: 'salon_default',
      salonName: 'Hair Beauty Studio',
      orderType: OrderType.home,
      status: BookingStatus.onTheWay,
      paymentMode: PaymentMode.upi,
      paymentStatus: PaymentStatus.pending,
      totalAmount: 1532.82,
      slotStart: DateTime.now().add(const Duration(minutes: 12)),
      worker: const WorkerModel(
        id: 'w_1',
        name: 'Ananya Verma',
        photo:
            'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=500&q=80',
        skills: ['Balayage', 'Styling', 'Bridal'],
        rating: 4.9,
        isVerified: true,
        isOnline: true,
        lat: 19.0607,
        lng: 72.8362,
      ),
      address: const AddressModel(
        id: 'addr_1',
        label: 'Home',
        line1: '14B, Pali Hill Residency, Bandra West',
        landmark: 'Near Carter Road Promenade',
        lat: 19.0654,
        lng: 72.8295,
      ),
      services: const [
        ServiceModel(
          id: 'srv_w1',
          name: 'Royal Layer Cut & Blowout',
          categoryId: 'cat_haircut',
          salonId: 'salon_default',
          gender: Gender.women,
          price: 999,
          homePrice: 1299,
          durationMin: 50,
          images: [
            'https://images.unsplash.com/photo-1562322140-8baeececf3df?auto=format&fit=crop&w=600&q=80',
          ],
        ),
      ],
    );
  }
}
