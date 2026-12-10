import 'package:get/get.dart';

import '../../../app/app_routes.dart';
import '../../../base/base_controller.dart';
import '../../../services/salon_context_service.dart';
import '../../services/models/service_model.dart';
import '../models/salon_model.dart';
import '../repository/salon_detail_repository.dart';

class SalonDetailController extends BaseController {
  SalonDetailController(this._repo);
  final SalonDetailRepository _repo;

  final salon = Rxn<SalonModel>();
  final services = <ServiceModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    final arg = Get.arguments;
    if (arg is SalonModel) {
      salon.value = arg;
      Get.find<SalonContextService>().setSalon(arg);
      fetchDetail(arg.id);
    } else {
      final id = Get.find<SalonContextService>().activeSalonId.value;
      if (id.isNotEmpty) fetchDetail(id);
    }
  }

  Future<void> fetchDetail(String salonId) async {
    await safeCall(() async {
      salon.value = await _repo.getSalon(salonId);
      services.assignAll(await _repo.getServices(salonId));
    });
  }

  void openServices() => Get.toNamed(AppRoutes.services);
}
