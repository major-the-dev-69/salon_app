import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../base/base_controller.dart';
import '../../../core/config/app_enums.dart';
import '../../../services/salon_context_service.dart';
import '../../bookings/models/booking_model.dart';
import '../../hairstyle_gallery/models/hairstyle_model.dart';
import '../../offers_loyalty/models/package_model.dart';
import '../../salon_detail/models/salon_model.dart';
import '../../services/models/category_model.dart';
import '../../services/models/service_model.dart';
import '../../slot_selection/models/worker_model.dart';
import '../repository/home_repository.dart';

abstract class HomeController extends BaseController {
  HomeController(this.repo);
  final HomeRepository repo;

  final currentNavIndex = 0.obs;
  final pageController = PageController();
  final selectedGender = Gender.women.obs;
  final orderType = OrderType.salon.obs;
  final searchController = TextEditingController();

  final categories = <CategoryModel>[].obs;
  final popularServices = <ServiceModel>[].obs;
  final trendingHairstyles = <HairstyleModel>[].obs;
  final topProfessionals = <WorkerModel>[].obs;
  final packages = <PackageModel>[].obs;
  final activeBooking = Rxn<BookingModel>();

  Future<void> loadHome();

  void setGender(Gender gender) {
    if (selectedGender.value == gender) return;
    selectedGender.value = gender;
    loadHome();
  }

  void setOrderType(OrderType type) {
    if (orderType.value == type) return;
    orderType.value = type;
    loadHome();
  }

  void onNavTap(int index) {
    if (currentNavIndex.value == index) return;
    currentNavIndex.value = index;
    if (pageController.hasClients) {
      pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void onPageChanged(int index) {
    if (currentNavIndex.value != index) {
      currentNavIndex.value = index;
    }
  }

  @override
  void onClose() {
    pageController.dispose();
    searchController.dispose();
    super.onClose();
  }
}

class SingleSalonHomeController extends HomeController {
  SingleSalonHomeController(super.repo);

  SalonContextService get _salonContext => Get.find<SalonContextService>();
  final salon = Rxn<SalonModel>();

  @override
  void onInit() {
    super.onInit();
    loadHome();
  }

  @override
  Future<void> loadHome() async {
    final salonId = _salonContext.activeSalonId.value;
    if (salonId.isEmpty) return;

    await safeCall(() async {
      final profile = await repo.getSalonProfile(salonId);
      salon.value = profile;
      _salonContext.setSalon(profile);

      categories.assignAll(
        await repo.getCategories(salonId, gender: selectedGender.value),
      );
      popularServices.assignAll(
        await repo.getServices(
          salonId,
          gender: selectedGender.value,
          orderType: orderType.value,
        ),
      );
      trendingHairstyles.assignAll(await repo.getHairstyles(salonId));
      topProfessionals.assignAll(await repo.getWorkers(salonId));
      packages.assignAll(await repo.getPackages(salonId));
      activeBooking.value = await repo.getActiveBooking();
    });
  }
}

class MultiSalonHomeController extends HomeController {
  MultiSalonHomeController(super.repo);

  final nearbySalons = <SalonModel>[].obs;
  final topRatedSalons = <SalonModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadHome();
  }

  @override
  Future<void> loadHome() async {
    await safeCall(() async {
      final salons = await repo.getSalons(query: searchController.text.trim());
      nearbySalons.assignAll(salons);
      final sorted = [...salons]
        ..sort((a, b) => b.rating.compareTo(a.rating));
      topRatedSalons.assignAll(sorted);
      activeBooking.value = await repo.getActiveBooking();
    });
  }
}
