import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/app_routes.dart';
import '../../../base/base_widget.dart';
import '../../../core/style/color/app_color.dart';
import '../../../core/utils/app_dimens.dart';
import '../controllers/service_in_progress_controller.dart';

class ServiceInProgressView extends BaseView<ServiceInProgressController> {
  const ServiceInProgressView({super.key});

  @override
  String get title => 'service_in_progress'.tr;

  @override
  Widget buildBody(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(AppDimens.padding16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            child: Padding(
              padding: EdgeInsets.all(AppDimens.paddingLarge),
              child: Column(
                children: [
                  Text(
                    'service_in_progress'.tr,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  SizedBox(height: AppDimens.spaceSmall),
                  Obx(
                    () => Text(
                      controller.formattedTimer,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Spacer(),
          ElevatedButton(
            onPressed: () => Get.toNamed(
              AppRoutes.completionVerify,
              arguments: controller.bookingId,
            ),
            child: Text('scan_end_qr'.tr),
          ),
          SizedBox(height: AppDimens.spaceSmall),
          OutlinedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.sos, color: AppColor.error),
            label: Text('sos'.tr),
          ),
        ],
      ),
    );
  }
}
