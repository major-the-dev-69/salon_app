import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/app_routes.dart';
import '../../../base/base_controller.dart';
import '../../../components/app_snack_bar.dart';
import '../../../core/config/app_enums.dart';
import '../../cart/controllers/cart_controller.dart';
import '../../cart/repository/cart_repository.dart';
import '../../services/models/service_model.dart';
import '../models/service_detail_model.dart';
import '../repository/service_detail_repository.dart';

class ServiceDetailController extends BaseController {
  ServiceDetailController(this._repo);
  final ServiceDetailRepository _repo;

  final service = Rxn<ServiceModel>();
  final detail = Rxn<ServiceDetailModel>();
  final selectedOrderType = OrderType.salon.obs;
  final currentImageIndex = 0.obs;
  final isFavorite = false.obs;
  final isDescriptionExpanded = false.obs;
  final compareSplit = 0.52.obs;
  final isHeaderCollapsed = false.obs;

  final pageController = PageController();
  final scrollController = ScrollController();

  @override
  void onInit() {
    super.onInit();
    if (Get.arguments is ServiceModel) {
      service.value = Get.arguments as ServiceModel;
    }
    scrollController.addListener(_onScroll);
    fetchDetail();
  }

  void _onScroll() {
    final collapsed = scrollController.hasClients && scrollController.offset > 220;
    if (isHeaderCollapsed.value != collapsed) {
      isHeaderCollapsed.value = collapsed;
    }
  }

  Future<void> fetchDetail() async {
    await safeCall(() async {
      final result = await _repo.getServiceDetail(service.value);
      detail.value = result;
      service.value = result.service;
      if (result.service.availability == ServiceAvailability.home) {
        selectedOrderType.value = OrderType.home;
      } else {
        selectedOrderType.value = OrderType.salon;
      }
    });
  }

  List<String> get galleryImages {
    final d = detail.value;
    if (d != null && d.gallery.isNotEmpty) return d.gallery;
    final s = service.value;
    if (s != null && s.images.isNotEmpty) return s.images;
    return const [];
  }

  double get activePrice {
    final s = service.value;
    if (s == null) return 0;
    return s.effectivePrice(selectedOrderType.value);
  }

  double? get activeOriginalPrice {
    final d = detail.value;
    if (d == null) return null;
    if (selectedOrderType.value == OrderType.home) {
      return d.originalHomePrice;
    }
    return d.originalPrice;
  }

  bool get supportsHomeService {
    final s = service.value;
    if (s == null) return false;
    return s.availability == ServiceAvailability.home ||
        s.availability == ServiceAvailability.both;
  }

  bool get supportsSalonVisit {
    final s = service.value;
    if (s == null) return false;
    return s.availability == ServiceAvailability.salon ||
        s.availability == ServiceAvailability.both;
  }

  void selectOrderType(OrderType type) {
    if (type == OrderType.home && !supportsHomeService) return;
    if (type == OrderType.salon && !supportsSalonVisit) return;
    selectedOrderType.value = type;
  }

  void onImageChanged(int index) {
    currentImageIndex.value = index;
  }

  void toggleFavorite() {
    isFavorite.value = !isFavorite.value;
    AppSnackBar.success(
      isFavorite.value
          ? 'added_to_favorites'.tr
          : 'removed_from_favorites'.tr,
    );
  }

  void onShare() {
    AppSnackBar.info('share_link_copied'.tr);
  }

  void toggleDescription() {
    isDescriptionExpanded.value = !isDescriptionExpanded.value;
  }

  void updateCompareSplit(double value) {
    compareSplit.value = value.clamp(0.12, 0.88);
  }

  CartController get cartController {
    if (!Get.isRegistered<CartController>()) {
      if (!Get.isRegistered<CartRepository>()) {
        Get.lazyPut<CartRepository>(() => CartRepository(), fenix: true);
      }
      Get.put<CartController>(
        CartController(Get.find<CartRepository>()),
        permanent: false,
      );
    }
    return Get.find<CartController>();
  }

  int get quantityInCart {
    final id = service.value?.id;
    if (id == null || !Get.isRegistered<CartController>()) return 0;
    final cart = Get.find<CartController>();
    final idx = cart.items.indexWhere((e) => e.service.id == id);
    return idx >= 0 ? cart.items[idx].quantity : 0;
  }

  void addToCart() {
    final s = service.value;
    if (s == null) return;
    final cart = cartController;
    cart.orderType.value = selectedOrderType.value;
    cart.addService(s);
  }

  void decrementFromCart() {
    final id = service.value?.id;
    if (id == null || !Get.isRegistered<CartController>()) return;
    Get.find<CartController>().removeService(id);
  }

  void bookNow() {
    final s = service.value;
    if (s == null) return;
    final cart = cartController;
    cart.orderType.value = selectedOrderType.value;
    final alreadyAdded = cart.items.any((e) => e.service.id == s.id);
    if (!alreadyAdded) {
      cart.addService(s);
    }
    Get.toNamed(AppRoutes.cart);
  }

  @override
  void onClose() {
    scrollController.removeListener(_onScroll);
    scrollController.dispose();
    pageController.dispose();
    super.onClose();
  }
}
