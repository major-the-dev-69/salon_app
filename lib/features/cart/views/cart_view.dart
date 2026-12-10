import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../base/base_widget.dart';
import '../../../components/empty_state_widget.dart';
import '../../../core/config/app_enums.dart';
import '../../../core/utils/app_dimens.dart';
import '../../../core/utils/date_time_utils.dart';
import '../controllers/cart_controller.dart';

class CartView extends BaseView<CartController> {
  const CartView({super.key});

  @override
  String get title => 'cart'.tr;

  @override
  Widget buildBody(BuildContext context) {
    return Obx(() {
      if (controller.items.isEmpty) {
        return EmptyStateWidget(title: 'no_services'.tr);
      }

      return Column(
        children: [
          Padding(
            padding: EdgeInsets.all(AppDimens.padding16),
            child: SegmentedButton<OrderType>(
              segments: [
                ButtonSegment(
                  value: OrderType.salon,
                  label: Text('visit_salon'.tr),
                ),
                ButtonSegment(
                  value: OrderType.home,
                  label: Text('home_service'.tr),
                ),
              ],
              selected: {controller.orderType.value},
              onSelectionChanged: (s) {
                controller.orderType.value = s.first;
                controller.refreshQuote();
              },
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: EdgeInsets.symmetric(horizontal: AppDimens.padding16),
              itemCount: controller.items.length,
              separatorBuilder: (_, _) =>
                  SizedBox(height: AppDimens.spaceSmall),
              itemBuilder: (_, index) {
                final item = controller.items[index];
                return Card(
                  child: ListTile(
                    title: Text(item.service.name),
                    subtitle: Text(
                      DateTimeUtils.formatCurrency(
                        item.service.effectivePrice(controller.orderType.value),
                      ),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.remove_circle_outline),
                          onPressed: () =>
                              controller.removeService(item.service.id),
                        ),
                        Text('${item.quantity}'),
                        IconButton(
                          icon: const Icon(Icons.add_circle_outline),
                          onPressed: () =>
                              controller.addService(item.service),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: EdgeInsets.all(AppDimens.padding16),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: controller.couponController,
                        decoration: InputDecoration(labelText: 'coupon_code'.tr),
                      ),
                    ),
                    SizedBox(width: AppDimens.spaceSmall),
                    TextButton(
                      onPressed: controller.applyCoupon,
                      child: Text('apply'.tr),
                    ),
                  ],
                ),
                SizedBox(height: AppDimens.spaceMedium),
                _Row(label: 'subtotal'.tr, amount: controller.subtotal.value),
                _Row(
                  label: 'travel_fee'.tr,
                  amount: controller.travelFee.value,
                ),
                _Row(label: 'tax'.tr, amount: controller.tax.value),
                _Row(label: 'discount'.tr, amount: -controller.discount.value),
                const Divider(),
                _Row(
                  label: 'total'.tr,
                  amount: controller.total.value,
                  isBold: true,
                ),
                SizedBox(height: AppDimens.spaceMedium),
                ElevatedButton(
                  onPressed: controller.proceedToCheckout,
                  child: Text('proceed'.tr),
                ),
              ],
            ),
          ),
        ],
      );
    });
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.label,
    required this.amount,
    this.isBold = false,
  });

  final String label;
  final double amount;
  final bool isBold;

  @override
  Widget build(BuildContext context) {
    final style = isBold
        ? Theme.of(context).textTheme.titleMedium
        : Theme.of(context).textTheme.bodyMedium;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style),
          Text(DateTimeUtils.formatCurrency(amount), style: style),
        ],
      ),
    );
  }
}
