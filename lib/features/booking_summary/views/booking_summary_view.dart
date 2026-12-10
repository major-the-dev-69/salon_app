import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../base/base_widget.dart';
import '../../../core/config/app_enums.dart';
import '../../../core/utils/app_dimens.dart';
import '../../../core/utils/date_time_utils.dart';
import '../../cart/controllers/cart_controller.dart';
import '../controllers/booking_summary_controller.dart';

class BookingSummaryView extends BaseView<BookingSummaryController> {
  const BookingSummaryView({super.key});

  @override
  String get title => 'booking_summary'.tr;

  @override
  Widget buildBody(BuildContext context) {
    final cart = Get.find<CartController>();
    return Obx(
      () => ListView(
        padding: EdgeInsets.all(AppDimens.padding16),
        children: [
          Card(
            child: Padding(
              padding: EdgeInsets.all(AppDimens.padding16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${DateTimeUtils.formatDate(controller.date)} • ${controller.slot}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  if (controller.worker != null) ...[
                    SizedBox(height: AppDimens.spaceXSmall),
                    Text(controller.worker!.name),
                  ],
                  SizedBox(height: AppDimens.spaceSmall),
                  Text(
                    '${'total'.tr}: ${DateTimeUtils.formatCurrency(cart.total.value)}',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: AppDimens.spaceMedium),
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
                selected: controller.paymentMode.value == m,
                onSelected: (_) => controller.paymentMode.value = m,
              );
            }).toList(),
          ),
          SizedBox(height: AppDimens.spaceLarge),
          ElevatedButton(
            onPressed:
                controller.isLoading.value ? null : controller.confirmBooking,
            child: Text('confirm_booking'.tr),
          ),
        ],
      ),
    );
  }
}
