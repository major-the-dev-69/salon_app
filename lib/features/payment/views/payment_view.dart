import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../base/base_widget.dart';
import '../../../core/config/app_enums.dart';
import '../../../core/utils/app_dimens.dart';
import '../../../core/utils/date_time_utils.dart';
import '../controllers/payment_controller.dart';

class PaymentView extends BaseView<PaymentController> {
  const PaymentView({super.key});

  @override
  String get title => 'payment'.tr;

  @override
  Widget buildBody(BuildContext context) {
    return Obx(
      () => Padding(
        padding: EdgeInsets.all(AppDimens.padding16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'payment_mode'.tr,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            SizedBox(height: AppDimens.spaceSmall),
            Wrap(
              spacing: 8,
              children: PaymentMode.values.map((m) {
                return ChoiceChip(
                  label: Text(m.name.toUpperCase()),
                  selected: controller.selectedMode.value == m,
                  onSelected: (_) => controller.selectedMode.value = m,
                );
              }).toList(),
            ),
            SizedBox(height: AppDimens.spaceLarge),
            Text('add_tip'.tr, style: Theme.of(context).textTheme.titleMedium),
            SizedBox(height: AppDimens.spaceSmall),
            Wrap(
              spacing: 8,
              children: [0.0, 20.0, 50.0, 100.0].map((t) {
                return ChoiceChip(
                  label: Text(DateTimeUtils.formatCurrency(t)),
                  selected: controller.tipAmount.value == t,
                  onSelected: (_) => controller.tipAmount.value = t,
                );
              }).toList(),
            ),
            const Spacer(),
            ElevatedButton(
              onPressed:
                  controller.isLoading.value ? null : controller.submitPayment,
              child: Text(
                controller.selectedMode.value == PaymentMode.cash
                    ? 'confirm_cash'.tr
                    : 'pay_online'.tr,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
