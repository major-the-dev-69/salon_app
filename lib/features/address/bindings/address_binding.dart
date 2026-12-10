import 'package:get/get.dart';

import '../controllers/address_controller.dart';
import '../repository/address_repository.dart';

class AddressBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AddressRepository>(() => AddressRepository());
    Get.lazyPut<AddressController>(
      () => AddressController(Get.find<AddressRepository>()),
      fenix: true,
    );
  }
}
