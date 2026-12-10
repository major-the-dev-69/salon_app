import 'package:get/get.dart';

import '../controllers/hairstyle_gallery_controller.dart';
import '../repository/hairstyle_gallery_repository.dart';

class HairstyleGalleryBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HairstyleGalleryRepository>(() => HairstyleGalleryRepository());
    Get.lazyPut<HairstyleGalleryController>(
      () => HairstyleGalleryController(Get.find<HairstyleGalleryRepository>()),
      fenix: true,
    );
  }
}
