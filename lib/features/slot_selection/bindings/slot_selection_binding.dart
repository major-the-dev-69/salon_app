import 'package:get/get.dart';

import '../controllers/slot_selection_controller.dart';
import '../repository/slot_selection_repository.dart';

class SlotSelectionBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SlotSelectionRepository>(() => SlotSelectionRepository());
    Get.lazyPut<SlotSelectionController>(
      () => SlotSelectionController(Get.find<SlotSelectionRepository>()),
      fenix: true,
    );
  }
}
