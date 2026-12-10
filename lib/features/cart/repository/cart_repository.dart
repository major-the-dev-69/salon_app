import 'package:get/get.dart';

import '../../../core/config/app_enums.dart';
import '../../../core/network/api_constants.dart';
import '../../../core/network/api_services.dart';
import '../models/cart_model.dart';

class CartRepository {
  ApiService get _api => Get.find<ApiService>();

  Future<CartModel> calculatePrice({
    required String salonId,
    required List<CartItemModel> items,
    required OrderType orderType,
    String? couponCode,
  }) async {
    final data = await _api.post(
      ApiConstants.cartPrice,
      data: {
        'salonId': salonId,
        'orderType': orderType.name,
        'couponCode': couponCode,
        'items': items
            .map((e) => {'serviceId': e.service.id, 'quantity': e.quantity})
            .toList(),
      },
    );
    return CartModel.fromJson(Map<String, dynamic>.from(data as Map));
  }
}
