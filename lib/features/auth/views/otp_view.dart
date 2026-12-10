import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../base/base_widget.dart';
import '../../../core/config/app_enums.dart';
import '../../../core/utils/app_dimens.dart';
import '../controllers/auth_controller.dart';

class OtpView extends BaseView<AuthController> {
  const OtpView({super.key});

  @override
  String get title => 'verify_otp'.tr;

  @override
  Widget buildBody(BuildContext context) {
    return Obx(() {
      if (controller.isNewUser.value) {
        return _buildProfileSetup(context);
      }
      return Padding(
        padding: EdgeInsets.all(AppDimens.paddingLarge),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'enter_otp'.tr,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            SizedBox(height: AppDimens.spaceMedium),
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
            ElevatedButton(
              onPressed:
                  controller.isLoading.value ? null : controller.verifyOtp,
              child: controller.isLoading.value
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text('verify_otp'.tr),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildProfileSetup(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(AppDimens.paddingLarge),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'complete_profile'.tr,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          SizedBox(height: AppDimens.spaceMedium),
          TextField(
            controller: controller.nameController,
            decoration: InputDecoration(labelText: 'full_name'.tr),
          ),
          SizedBox(height: AppDimens.spaceMedium),
          Text('gender'.tr, style: Theme.of(context).textTheme.titleMedium),
          SizedBox(height: AppDimens.spaceSmall),
          Wrap(
            spacing: 8,
            children: [Gender.women, Gender.men].map((g) {
              return ChoiceChip(
                label: Text(g.name.tr),
                selected: controller.selectedGender.value == g,
                onSelected: (_) => controller.selectedGender.value = g,
              );
            }).toList(),
          ),
          SizedBox(height: AppDimens.spaceLarge),
          ElevatedButton(
            onPressed:
                controller.isLoading.value ? null : controller.completeProfile,
            child: Text('proceed'.tr),
          ),
        ],
      ),
    );
  }
}
