import 'package:get/get.dart';

import '../../../app/app_routes.dart';
import '../../../base/base_controller.dart';
import '../../../services/salon_context_service.dart';
import '../../salon_detail/models/salon_model.dart';
import '../repository/salon_list_repository.dart';

class SalonListController extends BaseController {
  SalonListController(this._repo);
  final SalonListRepository _repo;

  final salons = <SalonModel>[].obs;
  final homeServiceOnly = false.obs;
  final sortBy = 'distance'.obs;
  final isMapView = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchSalons();
  }

  Future<void> fetchSalons() async {
    await safeCall(() async {
      salons.assignAll(
        await _repo.getSalons(
          homeServiceOnly: homeServiceOnly.value,
          sortBy: sortBy.value,
        ),
      );
    });
  }

  void openSalon(SalonModel salon) {
    Get.find<SalonContextService>().setSalon(salon);
    Get.toNamed(AppRoutes.salonDetail, arguments: salon);
  }
}
