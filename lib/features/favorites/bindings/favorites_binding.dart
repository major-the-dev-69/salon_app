import 'package:get/get.dart';

import '../controllers/favorites_controller.dart';
import '../repository/favorites_repository.dart';

class FavoritesBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<FavoritesRepository>(() => FavoritesRepository());
    Get.lazyPut<FavoritesController>(
      () => FavoritesController(Get.find<FavoritesRepository>()),
      fenix: true,
    );
  }
}
