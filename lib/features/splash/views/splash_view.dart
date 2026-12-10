import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../base/base_widget.dart';
import '../../../core/utils/app_dimens.dart';
import '../controllers/splash_controller.dart';

class SplashView extends BaseView<SplashController> {
  const SplashView({super.key});

  @override
  bool get showAppBar => false;

  @override
  Widget buildBody(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.content_cut_rounded,
            size: 64,
            color: theme.colorScheme.primary,
          ),
          SizedBox(height: AppDimens.spaceMedium),
          Text(
            'app_name'.tr,
            style: theme.textTheme.headlineSmall,
          ),
          SizedBox(height: AppDimens.spaceLarge),
          const CircularProgressIndicator(),
        ],
      ),
    );
  }
}
