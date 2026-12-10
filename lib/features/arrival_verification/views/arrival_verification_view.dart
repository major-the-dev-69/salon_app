import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../base/base_widget.dart';
import '../../../components/app_qr_scanner.dart';
import '../../../core/utils/app_dimens.dart';
import '../controllers/arrival_verification_controller.dart';

class ArrivalVerificationView extends BaseView<ArrivalVerificationController> {
  const ArrivalVerificationView({super.key});

  @override
  String get title => 'arrival_verification'.tr;

  @override
  Widget buildBody(BuildContext context) {
    return ListView(
      padding: EdgeInsets.all(AppDimens.padding16),
      children: [
        Text(
          'scan_start_qr'.tr,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        SizedBox(height: AppDimens.spaceSmall),
        AppQrScanner(onDetect: controller.verifyQr),
        SizedBox(height: AppDimens.spaceLarge),
        Text('or_enter_otp'.tr, style: Theme.of(context).textTheme.titleMedium),
        SizedBox(height: AppDimens.spaceSmall),
        TextField(
          controller: controller.otpController,
          keyboardType: TextInputType.number,
          maxLength: 4,
          decoration: InputDecoration(
            labelText: 'enter_otp'.tr,
            counterText: '',
          ),
        ),
        SizedBox(height: AppDimens.spaceMedium),
        Obx(
          () => ElevatedButton(
            onPressed: controller.isLoading.value ? null : controller.verifyOtp,
            child: Text('verify'.tr),
          ),
        ),
      ],
    );
  }
}
