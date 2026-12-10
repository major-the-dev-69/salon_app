import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/app_routes.dart';
import '../../../base/base_controller.dart';
import '../../../core/config/app_enums.dart';
import '../../../core/utils/date_time_utils.dart';
import '../../../services/salon_context_service.dart';
import '../../address/models/address_model.dart';
import '../../cart/controllers/cart_controller.dart';
import '../models/worker_model.dart';
import '../repository/slot_selection_repository.dart';

class SlotSelectionController extends BaseController {
  SlotSelectionController(this._repo);
  final SlotSelectionRepository _repo;

  final selectedDate = DateTime.now().obs;
  final slots = <String>[].obs;
  final selectedSlot = RxnString();
  final workers = <WorkerModel>[].obs;
  final selectedWorker = Rxn<WorkerModel>();
  final workerGenderPref = Gender.unisex.obs;
  final instructionsController = TextEditingController();

  AddressModel? address;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is Map<String, dynamic>) {
      address = args['address'] as AddressModel?;
    }
    loadSlotsAndWorkers();
  }

  Future<void> loadSlotsAndWorkers() async {
    final salonId = Get.find<SalonContextService>().activeSalonId.value;
    final cart = Get.find<CartController>();
    final serviceIds = cart.items.map((e) => e.service.id).toList();

    await safeCall(() async {
      if (salonId.isNotEmpty) {
        workers.assignAll(await _repo.getWorkers(salonId));
        slots.assignAll(
          await _repo.getSlots(
            salonId: salonId,
            date: DateTimeUtils.formatDate(
              selectedDate.value,
              pattern: 'yyyy-MM-dd',
            ),
            serviceIds: serviceIds,
            workerId: selectedWorker.value?.id,
          ),
        );
      }
      if (slots.isEmpty) {
        slots.assignAll(['10:00 AM', '11:30 AM', '02:00 PM', '04:30 PM']);
      }
      selectedSlot.value ??= slots.first;
    }, showErrorSnack: false);
  }

  void proceedToSummary() {
    Get.toNamed(
      AppRoutes.summary,
      arguments: {
        'address': address,
        'date': selectedDate.value,
        'slot': selectedSlot.value,
        'worker': selectedWorker.value,
        'instructions': instructionsController.text.trim(),
      },
    );
  }

  @override
  void onClose() {
    instructionsController.dispose();
    super.onClose();
  }
}
