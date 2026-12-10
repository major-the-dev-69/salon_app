import 'package:get/get.dart';

import '../core/config/app_config.dart';
import '../features/salon_detail/models/salon_model.dart';

/// Holds the active salon across the User App.
/// In singleSalon mode, initialized from [AppConfig.fixedSalonId].
/// In multiSalon mode, updated when the user opens/selects a salon.
class SalonContextService extends GetxService {
  final RxString activeSalonId = ''.obs;
  final Rxn<SalonModel> activeSalon = Rxn<SalonModel>();

  @override
  void onInit() {
    super.onInit();
    if (AppConfig.isSingleSalon) {
      activeSalonId.value = AppConfig.fixedSalonId;
    }
  }

  void setSalon(SalonModel salon) {
    activeSalon.value = salon;
    activeSalonId.value = salon.id;
  }

  void setSalonId(String id) {
    activeSalonId.value = id;
  }
}
