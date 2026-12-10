import 'package:get/get.dart';

import '../../../base/base_controller.dart';
import '../../services/models/service_model.dart';

class ServiceDetailController extends BaseController {
  final service = Rxn<ServiceModel>();

  @override
  void onInit() {
    super.onInit();
    if (Get.arguments is ServiceModel) {
      service.value = Get.arguments as ServiceModel;
    }
  }
}
