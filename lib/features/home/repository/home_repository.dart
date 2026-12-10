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
    final data = await _api.get(ApiConstants.salonDetail(salonId));
    return SalonModel.fromJson(Map<String, dynamic>.from(data as Map));
  }

  Future<List<SalonModel>> getSalons({String? query}) async {
    final data = await _api.get(
      ApiConstants.salons,
      queryParameters: {if (query != null && query.isNotEmpty) 'q': query},
    );
    return (data as List<dynamic>? ?? [])
        .map((e) => SalonModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<List<CategoryModel>> getCategories(
    String salonId, {
    required Gender gender,
  }) async {
    final data = await _api.get(
      ApiConstants.salonCategories(salonId),
      queryParameters: {'gender': gender.name},
    );
    return (data as List<dynamic>? ?? [])
        .map((e) => CategoryModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<List<ServiceModel>> getServices(
    String salonId, {
    required Gender gender,
    required OrderType orderType,
  }) async {
    final data = await _api.get(
      ApiConstants.salonServices(salonId),
      queryParameters: {
        'gender': gender.name,
        'availability': orderType.name,
      },
    );
    return (data as List<dynamic>? ?? [])
        .map((e) => ServiceModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<List<HairstyleModel>> getHairstyles(String salonId) async {
    final data = await _api.get(ApiConstants.salonHairstyles(salonId));
    return (data as List<dynamic>? ?? [])
        .map((e) => HairstyleModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<List<WorkerModel>> getWorkers(String salonId) async {
    final data = await _api.get(ApiConstants.salonWorkers(salonId));
    return (data as List<dynamic>? ?? [])
        .map((e) => WorkerModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<List<PackageModel>> getPackages(String salonId) async {
    final data = await _api.get(ApiConstants.salonPackages(salonId));
    return (data as List<dynamic>? ?? [])
        .map((e) => PackageModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<BookingModel?> getActiveBooking() async {
    final data = await _api.get(
      ApiConstants.bookings,
      queryParameters: {'status': 'ongoing'},
    );
    final list = data as List<dynamic>? ?? [];
    if (list.isEmpty) return null;
    return BookingModel.fromJson(Map<String, dynamic>.from(list.first));
  }
}
