import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/app_routes.dart';
import '../../../base/base_controller.dart';
import '../../../components/app_snack_bar.dart';
import '../../../core/config/app_enums.dart';
import '../../../services/salon_context_service.dart';
import '../../services/models/service_model.dart';
import '../models/cart_model.dart';
import '../repository/cart_repository.dart';

class CartController extends BaseController {
  CartController(this._repo);
  final CartRepository _repo;

  final couponController = TextEditingController();
  final items = <CartItemModel>[].obs;
  final cartSalonId = ''.obs;
  final orderType = OrderType.salon.obs;
  final couponCode = RxnString();

  final subtotal = 0.0.obs;
  final travelFee = 0.0.obs;
  final tax = 0.0.obs;
  final discount = 0.0.obs;
  final total = 0.0.obs;

  int get totalCount => items.fold(0, (sum, item) => sum + item.quantity);

  int get totalDurationMin => items.fold(
        0,
        (sum, item) => sum + item.service.durationMin * item.quantity,
      );

  Future<void> setOrderType(OrderType type) async {
    if (orderType.value == type) return;
    orderType.value = type;
    _recomputeLocal();
    await refreshQuote();
  }

  void addService(ServiceModel service) {
    final targetSalonId = service.salonId.isNotEmpty
        ? service.salonId
        : Get.find<SalonContextService>().activeSalonId.value;

    if (cartSalonId.value.isNotEmpty &&
        targetSalonId.isNotEmpty &&
        cartSalonId.value != targetSalonId &&
        items.isNotEmpty) {
      Get.defaultDialog(
        title: 'clear_cart_title'.tr,
        middleText: 'clear_cart_msg'.tr,
        textCancel: 'cancel'.tr,
        textConfirm: 'clear'.tr,
        onConfirm: () {
          clearCart();
          _addItem(service, targetSalonId);
          Get.back();
        },
      );
      return;
    }

    _addItem(service, targetSalonId);
  }

  void _addItem(ServiceModel service, String salonId) {
    if (salonId.isNotEmpty) cartSalonId.value = salonId;
    final idx = items.indexWhere((e) => e.service.id == service.id);
    if (idx >= 0) {
      items[idx] = items[idx].copyWith(quantity: items[idx].quantity + 1);
    } else {
      items.add(CartItemModel(service: service));
    }
    _recomputeLocal();
    AppSnackBar.success('${service.name} added');
  }

  void removeService(String serviceId) {
    final idx = items.indexWhere((e) => e.service.id == serviceId);
    if (idx < 0) return;
    if (items[idx].quantity > 1) {
      items[idx] = items[idx].copyWith(quantity: items[idx].quantity - 1);
    } else {
      items.removeAt(idx);
    }
    if (items.isEmpty) cartSalonId.value = '';
    _recomputeLocal();
  }

  void clearCart() {
    items.clear();
    cartSalonId.value = '';
    couponCode.value = null;
    couponController.clear();
    discount.value = 0.0;
    _recomputeLocal();
  }

  void removeCoupon() {
    couponCode.value = null;
    couponController.clear();
    discount.value = 0.0;
    _recomputeLocal();
  }

  Future<void> applyCoupon() async {
    final code = couponController.text.trim().toUpperCase();
    if (code.isEmpty) return;
    couponCode.value = code;
    couponController.text = code;
    _recomputeLocal();
    await refreshQuote();
  }

  Future<void> refreshQuote() async {
    if (items.isEmpty) {
      _recomputeLocal();
      return;
    }
    await safeCall(
      () async {
        final quote = await _repo.calculatePrice(
          salonId: cartSalonId.value,
          items: items,
          orderType: orderType.value,
          couponCode: couponCode.value,
        );
        subtotal.value = quote.subtotal;
        travelFee.value = quote.travelFee;
        tax.value = quote.tax;
        discount.value = quote.discount;
        total.value = quote.total;
      },
      showLoader: false,
      showErrorSnack: false,
    );
  }

  void _recomputeLocal() {
    final sub = items.fold<double>(
      0.0,
      (sum, e) => sum + e.service.effectivePrice(orderType.value) * e.quantity,
    );
    subtotal.value = sub;
    travelFee.value = orderType.value == OrderType.home && sub > 0 ? 49.0 : 0.0;
    tax.value = sub * 0.18;
    total.value = (sub + travelFee.value + tax.value - discount.value)
        .clamp(0.0, double.infinity);
  }

  void proceedToCheckout() {
    if (orderType.value == OrderType.home) {
      Get.toNamed(AppRoutes.address);
    } else {
      Get.toNamed(AppRoutes.slot);
    }
  }

  @override
  void onClose() {
    couponController.dispose();
    super.onClose();
  }
}
