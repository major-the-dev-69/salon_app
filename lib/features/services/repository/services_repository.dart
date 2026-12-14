// ignore_for_file: unused_import, unused_element

import 'package:get/get.dart';

import '../../../core/config/app_enums.dart';
import '../../../core/network/api_constants.dart';
import '../../../core/network/api_services.dart';
import '../models/category_model.dart';
import '../models/service_model.dart';

class ServicesRepository {
  ApiService get _api => Get.find<ApiService>();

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
    await Future<void>.delayed(const Duration(milliseconds: 200));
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
    await Future<void>.delayed(const Duration(milliseconds: 200));
    if (gender == Gender.men) {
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
      ServiceModel(
        id: 'srv_w5',
        name: 'Gel Manicure & Nail Art',
        categoryId: 'cat_nails',
        salonId: salonId,
        gender: Gender.women,
        price: 1299,
        homePrice: 1599,
        durationMin: 55,
        images: const [
          'https://images.unsplash.com/photo-1604654894610-df63bc536371?auto=format&fit=crop&w=800&q=80',
        ],
        description: 'Cuticle care, builder gel coat, and custom champagne art.',
      ),
    ];
  }
}
