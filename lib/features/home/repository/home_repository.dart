// ignore_for_file: unused_import, unused_element

import 'package:get/get.dart';

import '../../../core/config/app_enums.dart';
import '../../../core/network/api_constants.dart';
import '../../../core/network/api_services.dart';
import '../../bookings/models/booking_model.dart';
import '../../hairstyle_gallery/models/hairstyle_model.dart';
import '../../offers_loyalty/models/package_model.dart';
import '../../salon_detail/models/salon_model.dart';
import '../../services/models/category_model.dart';
import '../../services/models/service_model.dart';
import '../../slot_selection/models/worker_model.dart';

class HomeRepository {
  ApiService get _api => Get.find<ApiService>();

  Future<SalonModel> getSalonProfile(String salonId) async {
    // final data = await _api.get(ApiConstants.salonDetail(salonId));
    // return SalonModel.fromJson(Map<String, dynamic>.from(data as Map));
    await Future<void>.delayed(const Duration(milliseconds: 250));
    return SalonModel(
      id: salonId,
      name: 'Hair Beauty Studio',
      logo:
          'https://images.unsplash.com/photo-1560066984-138dadb4c035?auto=format&fit=crop&w=400&q=80',
      cover:
          'https://images.unsplash.com/photo-1522337360788-8b13dee7a37e?auto=format&fit=crop&w=1200&q=80',
      address: '24, Linking Road, Bandra West, Mumbai',
      timings: '09:30 AM – 09:30 PM',
      rating: 4.9,
      reviewCount: 428,
      offersHomeService: true,
    );
  }

  Future<List<SalonModel>> getSalons({String? query}) async {
    // final data = await _api.get(
    //   ApiConstants.salons,
    //   queryParameters: {if (query != null && query.isNotEmpty) 'q': query},
    // );
    // return (data as List<dynamic>? ?? [])
    //     .map((e) => SalonModel.fromJson(Map<String, dynamic>.from(e)))
    //     .toList();
    await Future<void>.delayed(const Duration(milliseconds: 250));
    const all = [
      SalonModel(
        id: 'salon_default',
        name: 'Hair Beauty Studio',
        cover:
            'https://images.unsplash.com/photo-1560066984-138dadb4c035?auto=format&fit=crop&w=1000&q=80',
        address: 'Bandra West, Mumbai',
        timings: '09:30 AM – 09:30 PM',
        rating: 4.9,
        reviewCount: 428,
      ),
      SalonModel(
        id: 'salon_2',
        name: 'Velvet Crown Lounge',
        cover:
            'https://images.unsplash.com/photo-1521590832167-7bcbfaa6381f?auto=format&fit=crop&w=1000&q=80',
        address: 'Juhu Tara Road, Mumbai',
        timings: '10:00 AM – 09:00 PM',
        rating: 4.8,
        reviewCount: 312,
      ),
      SalonModel(
        id: 'salon_3',
        name: 'Aurelia Hair & Spa',
        cover:
            'https://images.unsplash.com/photo-1595476108010-b4d1f102b1b1?auto=format&fit=crop&w=1000&q=80',
        address: 'Lower Parel, Mumbai',
        timings: '10:00 AM – 10:00 PM',
        rating: 4.7,
        reviewCount: 205,
      ),
    ];
    if (query == null || query.isEmpty) return all;
    final q = query.toLowerCase();
    return all
        .where(
          (s) =>
              s.name.toLowerCase().contains(q) ||
              s.address.toLowerCase().contains(q),
        )
        .toList();
  }

  Future<List<CategoryModel>> getCategories(
    String salonId, {
    required Gender gender,
  }) async {
    // final data = await _api.get(
    //   ApiConstants.salonCategories(salonId),
    //   queryParameters: {'gender': gender.name},
    // );
    // return (data as List<dynamic>? ?? [])
    //     .map((e) => CategoryModel.fromJson(Map<String, dynamic>.from(e)))
    //     .toList();
    return const [
      CategoryModel(
        id: 'cat_haircut',
        name: 'Haircut & Style',
        icon:
            'https://images.unsplash.com/photo-1562322140-8baeececf3df?auto=format&fit=crop&w=500&q=80',
        order: 1,
      ),
      CategoryModel(
        id: 'cat_color',
        name: 'Hair Color',
        icon:
            'https://images.unsplash.com/photo-1522337094846-8a818192de1f?auto=format&fit=crop&w=500&q=80',
        order: 2,
      ),
      CategoryModel(
        id: 'cat_spa',
        name: 'Hair Spa',
        icon:
            'https://images.unsplash.com/photo-1519823551278-64ac92734fb1?auto=format&fit=crop&w=500&q=80',
        order: 3,
      ),
      CategoryModel(
        id: 'cat_bridal',
        name: 'Bridal Glow',
        icon:
            'https://images.unsplash.com/photo-1487412947147-5cebf100ffc2?auto=format&fit=crop&w=500&q=80',
        order: 4,
      ),
      CategoryModel(
        id: 'cat_nails',
        name: 'Nails & Care',
        icon:
            'https://images.unsplash.com/photo-1604654894610-df63bc536371?auto=format&fit=crop&w=500&q=80',
        order: 5,
      ),
    ];
  }

  Future<List<ServiceModel>> getServices(
    String salonId, {
    required Gender gender,
    required OrderType orderType,
  }) async {
    // final data = await _api.get(
    //   ApiConstants.salonServices(salonId),
    //   queryParameters: {
    //     'gender': gender.name,
    //     'availability': orderType.name,
    //   },
    // );
    // return (data as List<dynamic>? ?? [])
    //     .map((e) => ServiceModel.fromJson(Map<String, dynamic>.from(e)))
    //     .toList();
    final isMen = gender == Gender.men;
    if (isMen) {
      return [
        ServiceModel(
          id: 'srv_m1',
          name: 'Signature Taper & Beard Sculpt',
          categoryId: 'cat_haircut',
          salonId: salonId,
          gender: Gender.men,
          price: 699,
          homePrice: 899,
          durationMin: 45,
          images: const [
            'https://images.unsplash.com/photo-1503951914875-452162b0f3f1?auto=format&fit=crop&w=800&q=80',
          ],
          description: 'Precision scissor & clipper cut with hot towel finish.',
        ),
        ServiceModel(
          id: 'srv_m2',
          name: 'Charcoal Detox Facial & Spa',
          categoryId: 'cat_spa',
          salonId: salonId,
          gender: Gender.men,
          price: 1199,
          homePrice: 1499,
          durationMin: 60,
          images: const [
            'https://images.unsplash.com/photo-1570172619644-dfd03ed5d881?auto=format&fit=crop&w=800&q=80',
          ],
          description: 'Deep pore cleansing, steam therapy, and scalp massage.',
        ),
        ServiceModel(
          id: 'srv_m3',
          name: 'Keratin Smooth & Shine',
          categoryId: 'cat_color',
          salonId: salonId,
          gender: Gender.men,
          price: 1899,
          homePrice: 2199,
          durationMin: 75,
          images: const [
            'https://images.unsplash.com/photo-1622286342621-4bd786c2447c?auto=format&fit=crop&w=800&q=80',
          ],
          description: 'Frizz-control keratin infusion for natural shine.',
        ),
      ];
    }

    return [
      ServiceModel(
        id: 'srv_w1',
        name: 'Royal Layer Cut & Blowout',
        categoryId: 'cat_haircut',
        salonId: salonId,
        gender: Gender.women,
        price: 999,
        homePrice: 1299,
        durationMin: 50,
        images: const [
          'https://images.unsplash.com/photo-1562322140-8baeececf3df?auto=format&fit=crop&w=800&q=80',
        ],
        description: 'Custom face-framing layers with glossy salon blowout.',
      ),
      ServiceModel(
        id: 'srv_w2',
        name: 'Balayage & Rose Gold Gloss',
        categoryId: 'cat_color',
        salonId: salonId,
        gender: Gender.women,
        price: 3499,
        homePrice: 3999,
        durationMin: 120,
        images: const [
          'https://images.unsplash.com/photo-1522337360788-8b13dee7a37e?auto=format&fit=crop&w=800&q=80',
        ],
        description: 'Hand-painted sunlit highlights with bond-repair gloss.',
      ),
      ServiceModel(
        id: 'srv_w3',
        name: 'Moroccan Argan Hair Spa',
        categoryId: 'cat_spa',
        salonId: salonId,
        gender: Gender.women,
        price: 1499,
        homePrice: 1799,
        durationMin: 60,
        images: const [
          'https://images.unsplash.com/photo-1519823551278-64ac92734fb1?auto=format&fit=crop&w=800&q=80',
        ],
        description: 'Deep nourishing mask, mist steam, and relaxing massage.',
      ),
      ServiceModel(
        id: 'srv_w4',
        name: 'Bridal Radiance Makeup',
        categoryId: 'cat_bridal',
        salonId: salonId,
        gender: Gender.women,
        price: 5999,
        homePrice: 6999,
        durationMin: 150,
        images: const [
          'https://images.unsplash.com/photo-1487412947147-5cebf100ffc2?auto=format&fit=crop&w=800&q=80',
        ],
        description: 'HD airbrush finish with hairstyling and draping.',
      ),
    ];
  }

  Future<List<HairstyleModel>> getHairstyles(String salonId) async {
    // final data = await _api.get(ApiConstants.salonHairstyles(salonId));
    // return (data as List<dynamic>? ?? [])
    //     .map((e) => HairstyleModel.fromJson(Map<String, dynamic>.from(e)))
    //     .toList();
    return const [
      HairstyleModel(
        id: 'hs_1',
        title: 'Soft Champagne Waves',
        images: [
          'https://images.unsplash.com/photo-1519699047748-de8e457a634e?auto=format&fit=crop&w=700&q=80',
        ],
        tags: ['Trending', 'Waves'],
        gender: Gender.women,
        isFeatured: true,
      ),
      HairstyleModel(
        id: 'hs_2',
        title: 'Silk Blowout Layers',
        images: [
          'https://images.unsplash.com/photo-1522337094846-8a818192de1f?auto=format&fit=crop&w=700&q=80',
        ],
        tags: ['Volume', 'Gloss'],
        gender: Gender.women,
        isFeatured: true,
      ),
      HairstyleModel(
        id: 'hs_3',
        title: 'Textured Executive Fade',
        images: [
          'https://images.unsplash.com/photo-1599351431202-1e0f0137899a?auto=format&fit=crop&w=700&q=80',
        ],
        tags: ['Sharp', 'Modern'],
        gender: Gender.men,
      ),
      HairstyleModel(
        id: 'hs_4',
        title: 'Bridal Floral Updo',
        images: [
          'https://images.unsplash.com/photo-1595476108010-b4d1f102b1b1?auto=format&fit=crop&w=700&q=80',
        ],
        tags: ['Bridal', 'Classic'],
        gender: Gender.women,
        isFeatured: true,
      ),
    ];
  }

  Future<List<WorkerModel>> getWorkers(String salonId) async {
    // final data = await _api.get(ApiConstants.salonWorkers(salonId));
    // return (data as List<dynamic>? ?? [])
    //     .map((e) => WorkerModel.fromJson(Map<String, dynamic>.from(e)))
    //     .toList();
    return const [
      WorkerModel(
        id: 'w_1',
        name: 'Ananya Verma',
        photo:
            'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=500&q=80',
        skills: ['Balayage', 'Bridal'],
        rating: 4.9,
        isVerified: true,
        isOnline: true,
      ),
      WorkerModel(
        id: 'w_2',
        name: 'Kabir Mehta',
        photo:
            'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&w=500&q=80',
        skills: ['Precision Cut', 'Keratin'],
        rating: 4.8,
        isVerified: true,
        isOnline: true,
      ),
      WorkerModel(
        id: 'w_3',
        name: 'Meera Kapoor',
        photo:
            'https://images.unsplash.com/photo-1544005313-94ddf0286df2?auto=format&fit=crop&w=500&q=80',
        skills: ['Hair Spa', 'Styling'],
        rating: 4.9,
        isVerified: true,
        isOnline: false,
      ),
    ];
  }

  Future<List<PackageModel>> getPackages(String salonId) async {
    // final data = await _api.get(ApiConstants.salonPackages(salonId));
    // return (data as List<dynamic>? ?? [])
    //     .map((e) => PackageModel.fromJson(Map<String, dynamic>.from(e)))
    //     .toList();
    return const [
      PackageModel(
        id: 'pkg_1',
        name: 'Royal Glow Ritual',
        serviceIds: ['srv_w1', 'srv_w3'],
        price: 1999,
        validity: 'Valid 30 days',
        description: 'Haircut + Blowout + Moroccan Argan Hair Spa',
      ),
      PackageModel(
        id: 'pkg_2',
        name: 'Bridal Luxe Suite',
        serviceIds: ['srv_w2', 'srv_w4'],
        price: 7999,
        validity: 'Save ₹1,500',
        description: 'Balayage Gloss + Bridal Radiance Makeup',
      ),
    ];
  }

  Future<BookingModel?> getActiveBooking() async {
    // final data = await _api.get(
    //   ApiConstants.bookings,
    //   queryParameters: {'status': 'ongoing'},
    // );
    // final list = data as List<dynamic>? ?? [];
    // if (list.isEmpty) return null;
    // return BookingModel.fromJson(Map<String, dynamic>.from(list.first));
    return null;
  }
}
