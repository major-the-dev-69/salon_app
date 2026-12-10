import 'package:get/get.dart';

import '../../../base/base_controller.dart';
import '../../../core/config/app_enums.dart';
import '../../../services/salon_context_service.dart';
import '../models/category_model.dart';
import '../models/service_model.dart';
import '../repository/services_repository.dart';

class ServicesController extends BaseController {
  ServicesController(this._repo);
  final ServicesRepository _repo;

  final categories = <CategoryModel>[].obs;
  final services = <ServiceModel>[].obs;
  final selectedCategoryId = ''.obs;
  final selectedGender = Gender.women.obs;
  final orderType = OrderType.salon.obs;

  @override
  void onInit() {
    super.onInit();
    fetchCatalog();
  }

  Future<void> fetchCatalog() async {
    final salonId = Get.find<SalonContextService>().activeSalonId.value;
    if (salonId.isEmpty) return;

    await safeCall(() async {
      categories.assignAll(
        await _repo.getCategories(salonId, gender: selectedGender.value),
      );
      services.assignAll(
        await _repo.getServices(
          salonId,
          gender: selectedGender.value,
          orderType: orderType.value,
        ),
      );
    });
  }

  List<ServiceModel> get filteredServices {
    if (selectedCategoryId.value.isEmpty) return services;
    return services
        .where((s) => s.categoryId == selectedCategoryId.value)
        .toList();
  }
}
