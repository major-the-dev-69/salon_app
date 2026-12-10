import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/app_routes.dart';
import '../../../base/base_controller.dart';
import '../../../services/location_service.dart';
import '../models/address_model.dart';
import '../repository/address_repository.dart';

class AddressController extends BaseController {
  AddressController(this._repo);
  final AddressRepository _repo;

  final addresses = <AddressModel>[].obs;
  final selectedAddress = Rxn<AddressModel>();

  final labelController = TextEditingController(text: 'Home');
  final line1Controller = TextEditingController();
  final landmarkController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    fetchAddresses();
  }

  Future<void> fetchAddresses() async {
    await safeCall(() async {
      addresses.assignAll(await _repo.getAddresses());
      if (addresses.isNotEmpty) {
        selectedAddress.value = addresses.first;
      }
    });
  }

  Future<void> saveNewAddress() async {
    if (line1Controller.text.trim().isEmpty) return;
    await safeCall(() async {
      final pos = await Get.find<LocationService>().getCurrentPosition();
      final created = await _repo.addAddress(
        AddressModel(
          id: '',
          label: labelController.text.trim(),
          line1: line1Controller.text.trim(),
          landmark: landmarkController.text.trim(),
          lat: pos?.latitude ?? 0.0,
          lng: pos?.longitude ?? 0.0,
        ),
      );
      addresses.add(created);
      selectedAddress.value = created;
      line1Controller.clear();
      landmarkController.clear();
    });
  }

  void proceed() {
    Get.toNamed(AppRoutes.slot, arguments: {'address': selectedAddress.value});
  }

  @override
  void onClose() {
    labelController.dispose();
    line1Controller.dispose();
    landmarkController.dispose();
    super.onClose();
  }
}
