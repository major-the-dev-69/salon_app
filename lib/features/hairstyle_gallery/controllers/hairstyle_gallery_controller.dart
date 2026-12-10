import 'package:get/get.dart';

import '../../../base/base_controller.dart';
import '../../../services/salon_context_service.dart';
import '../models/hairstyle_model.dart';
import '../repository/hairstyle_gallery_repository.dart';

class HairstyleGalleryController extends BaseController {
  HairstyleGalleryController(this._repo);
  final HairstyleGalleryRepository _repo;

  final hairstyles = <HairstyleModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchGallery();
  }

  Future<void> fetchGallery() async {
    final salonId = Get.find<SalonContextService>().activeSalonId.value;
    if (salonId.isEmpty) return;

    await safeCall(() async {
      hairstyles.assignAll(await _repo.getHairstyles(salonId));
    });
  }
}
