import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../base/base_widget.dart';
import '../../../core/utils/app_dimens.dart';
import '../controllers/auth_controller.dart';

class LoginView extends BaseView<AuthController> {
  const LoginView({super.key});

  @override
  bool get showAppBar => false;

  @override
  Widget buildBody(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.all(AppDimens.paddingLarge),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Icon(
            Icons.content_cut_rounded,
            size: 56,
            color: theme.colorScheme.primary,
          ),
          SizedBox(height: AppDimens.spaceMedium),
          Text(
            'app_name'.tr,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall,
          ),
          SizedBox(height: AppDimens.spaceXLarge),
          TextField(
            controller: controller.phoneController,
            keyboardType: TextInputType.phone,
            maxLength: 10,
            decoration: InputDecoration(
              labelText: 'enter_phone'.tr,
              prefixText: '+91 ',
              counterText: '',
            ),
          ),
          SizedBox(height: AppDimens.spaceMedium),
          Obx(
            () => ElevatedButton(
              onPressed:
                  controller.isLoading.value ? null : controller.sendOtp,
              child: controller.isLoading.value
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text('send_otp'.tr),
            ),
          ),
        ],
      ),
    );
  }
}
