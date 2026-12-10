import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../base/base_widget.dart';
import '../../../components/app_state_widgets.dart';
import '../../../components/empty_state_widget.dart';
import '../../../core/utils/app_dimens.dart';
import '../controllers/address_controller.dart';

class AddressView extends BaseView<AddressController> {
  const AddressView({super.key});

  @override
  String get title => 'select_address'.tr;

  @override
  Widget buildBody(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value && controller.addresses.isEmpty) {
        return const AppLoadingState();
      }
      return Padding(
        padding: EdgeInsets.all(AppDimens.padding16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: controller.addresses.isEmpty
                  ? EmptyStateWidget(title: 'no_addresses'.tr)
                  : ListView.separated(
                      itemCount: controller.addresses.length,
                      separatorBuilder: (_, _) =>
                          SizedBox(height: AppDimens.spaceSmall),
                      itemBuilder: (_, index) {
                        final addr = controller.addresses[index];
                        final selected =
                            controller.selectedAddress.value?.id == addr.id;
                        return Card(
                          child: ListTile(
                            title: Text(addr.label),
                            subtitle: Text(addr.line1),
                            trailing: Icon(
                              selected
                                  ? Icons.radio_button_checked
                                  : Icons.radio_button_off,
                            ),
                            onTap: () =>
                                controller.selectedAddress.value = addr,
                          ),
                        );
                      },
                    ),
            ),
            TextField(
              controller: controller.line1Controller,
              decoration: InputDecoration(labelText: 'address_line'.tr),
            ),
            SizedBox(height: AppDimens.spaceSmall),
            OutlinedButton(
              onPressed: controller.saveNewAddress,
              child: Text('add_address'.tr),
            ),
            SizedBox(height: AppDimens.spaceSmall),
            ElevatedButton(
              onPressed: controller.selectedAddress.value == null
                  ? null
                  : controller.proceed,
              child: Text('proceed'.tr),
            ),
          ],
        ),
      );
    });
  }
}
