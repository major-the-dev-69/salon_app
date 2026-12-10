import 'package:get/get.dart';

import '../../../core/network/api_constants.dart';
import '../../../core/network/api_services.dart';
import '../models/address_model.dart';

class AddressRepository {
  ApiService get _api => Get.find<ApiService>();

  Future<List<AddressModel>> getAddresses() async {
    final data = await _api.get(ApiConstants.addresses);
    return (data as List<dynamic>? ?? [])
        .map((e) => AddressModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<AddressModel> addAddress(AddressModel address) async {
    final data = await _api.post(ApiConstants.addresses, data: address.toJson());
    return AddressModel.fromJson(Map<String, dynamic>.from(data as Map));
  }
}
