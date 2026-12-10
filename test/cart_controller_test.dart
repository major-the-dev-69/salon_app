import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:go_service/core/config/app_enums.dart';
import 'package:go_service/features/cart/controllers/cart_controller.dart';
import 'package:go_service/features/cart/repository/cart_repository.dart';
import 'package:go_service/features/services/models/service_model.dart';
import 'package:go_service/services/salon_context_service.dart';

void main() {
  setUp(() {
    Get.testMode = true;
    Get.put(SalonContextService());
  });

  tearDown(Get.reset);

  test('CartController adds, increments, and removes services', () {
    final controller = CartController(CartRepository());
    const service = ServiceModel(
      id: 's1',
      name: 'Haircut',
      categoryId: 'c1',
      salonId: 'salon_1',
      price: 300,
      homePrice: 400,
      durationMin: 30,
    );

    controller.addService(service);
    expect(controller.items.length, 1);
    expect(controller.totalCount, 1);
    expect(controller.subtotal.value, 300);

    controller.addService(service);
    expect(controller.totalCount, 2);
    expect(controller.subtotal.value, 600);

    controller.orderType.value = OrderType.home;
    controller.addService(service);
    expect(controller.totalCount, 3);
    expect(controller.subtotal.value, 1200);
    expect(controller.travelFee.value, 49);

    controller.removeService('s1');
    expect(controller.totalCount, 2);
  });
}
