// ignore_for_file: unused_import, unused_element

import 'package:get/get.dart';

import '../../../core/config/app_enums.dart';
import '../../../core/network/api_constants.dart';
import '../../../core/network/api_services.dart';
import '../../services/models/service_model.dart';
import '../../slot_selection/models/worker_model.dart';
import '../models/booking_model.dart';

class BookingsRepository {
  ApiService get _api => Get.find<ApiService>();

  Future<List<BookingModel>> getBookings({required int status}) async {
    // final statusMap = ['upcoming', 'ongoing', 'completed', 'cancelled'];
    // final statusKey =
    //     status >= 0 && status < statusMap.length ? statusMap[status] : 'upcoming';
    // final data = await _api.get(
    //   ApiConstants.bookings,
    //   queryParameters: {'status': statusKey},
    // );
    // return (data as List<dynamic>? ?? [])
    //     .map((e) => BookingModel.fromJson(Map<String, dynamic>.from(e)))
    //     .toList();
    await Future<void>.delayed(const Duration(milliseconds: 200));
    final now = DateTime.now();
    const stylistAnanya = WorkerModel(
      id: 'w_1',
      name: 'Ananya Verma',
      photo:
          'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=500&q=80',
      skills: ['Balayage', 'Bridal'],
      rating: 4.9,
      isVerified: true,
      isOnline: true,
    );
    const stylistKabir = WorkerModel(
      id: 'w_2',
      name: 'Kabir Mehta',
      photo:
          'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&w=500&q=80',
      skills: ['Precision Cut', 'Keratin'],
      rating: 4.8,
      isVerified: true,
      isOnline: true,
    );

    switch (status) {
      case 0:
        return [
          BookingModel(
            id: 'bk_101',
            salonId: 'salon_default',
            salonName: 'Hair Beauty Studio',
            worker: stylistAnanya,
            orderType: OrderType.salon,
            services: const [
              ServiceModel(
                id: 'srv_w1',
                name: 'Royal Layer Cut & Blowout',
                categoryId: 'cat_haircut',
                price: 999,
                durationMin: 50,
                images: [
                  'https://images.unsplash.com/photo-1562322140-8baeececf3df?auto=format&fit=crop&w=800&q=80',
                ],
              ),
            ],
            slotStart: now.add(const Duration(days: 1, hours: 3)),
            status: BookingStatus.accepted,
            paymentMode: PaymentMode.upi,
            paymentStatus: PaymentStatus.paid,
            totalAmount: 999,
          ),
        ];
      case 1:
        return [
          BookingModel(
            id: 'bk_102',
            salonId: 'salon_default',
            salonName: 'Hair Beauty Studio',
            worker: stylistKabir,
            orderType: OrderType.home,
            services: const [
              ServiceModel(
                id: 'srv_w3',
                name: 'Moroccan Argan Hair Spa',
                categoryId: 'cat_spa',
                price: 1799,
                durationMin: 60,
                images: [
                  'https://images.unsplash.com/photo-1519823551278-64ac92734fb1?auto=format&fit=crop&w=800&q=80',
                ],
              ),
            ],
            slotStart: now,
            status: BookingStatus.inProgress,
            paymentMode: PaymentMode.cash,
            paymentStatus: PaymentStatus.pending,
            totalAmount: 1799,
            startedAt: now.subtract(const Duration(minutes: 15)),
          ),
        ];
      case 2:
        return [
          BookingModel(
            id: 'bk_103',
            salonId: 'salon_default',
            salonName: 'Hair Beauty Studio',
            worker: stylistAnanya,
            orderType: OrderType.salon,
            services: const [
              ServiceModel(
                id: 'srv_w2',
                name: 'Balayage & Rose Gold Gloss',
                categoryId: 'cat_color',
                price: 3499,
                durationMin: 120,
                images: [
                  'https://images.unsplash.com/photo-1522337360788-8b13dee7a37e?auto=format&fit=crop&w=800&q=80',
                ],
              ),
            ],
            slotStart: now.subtract(const Duration(days: 6)),
            status: BookingStatus.completed,
            paymentMode: PaymentMode.card,
            paymentStatus: PaymentStatus.paid,
            totalAmount: 3499,
          ),
        ];
      default:
        return [
          BookingModel(
            id: 'bk_104',
            salonId: 'salon_default',
            salonName: 'Hair Beauty Studio',
            worker: stylistKabir,
            orderType: OrderType.salon,
            services: const [
              ServiceModel(
                id: 'srv_w5',
                name: 'Gel Manicure & Nail Art',
                categoryId: 'cat_nails',
                price: 1299,
                durationMin: 55,
                images: [
                  'https://images.unsplash.com/photo-1604654894610-df63bc536371?auto=format&fit=crop&w=800&q=80',
                ],
              ),
            ],
            slotStart: now.subtract(const Duration(days: 12)),
            status: BookingStatus.cancelled,
            paymentMode: PaymentMode.cash,
            paymentStatus: PaymentStatus.pending,
            totalAmount: 1299,
          ),
        ];
    }
  }

  Future<void> cancelBooking(String id) async {
    // await _api.post(ApiConstants.cancelBooking(id));
    await Future<void>.delayed(const Duration(milliseconds: 250));
  }
}
