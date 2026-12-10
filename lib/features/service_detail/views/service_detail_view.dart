import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/app_routes.dart';
import '../../../base/base_widget.dart';
import '../../../components/empty_state_widget.dart';
import '../../../core/utils/app_dimens.dart';
import '../../../core/utils/date_time_utils.dart';
import '../../cart/controllers/cart_controller.dart';
import '../controllers/service_detail_controller.dart';

class ServiceDetailView extends BaseView<ServiceDetailController> {
  const ServiceDetailView({super.key});

  @override
  String get title => controller.service.value?.name ?? 'services'.tr;

  @override
  Widget buildBody(BuildContext context) {
    final cart = Get.find<CartController>();
    return Obx(() {
      final s = controller.service.value;
      if (s == null) return EmptyStateWidget(title: 'no_services'.tr);

      return Padding(
        padding: EdgeInsets.all(AppDimens.padding16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(s.name, style: Theme.of(context).textTheme.headlineSmall),
            SizedBox(height: AppDimens.spaceSmall),
            Text(
              '${DateTimeUtils.formatDurationMinutes(s.durationMin)} • ${DateTimeUtils.formatCurrency(s.price)}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            SizedBox(height: AppDimens.spaceMedium),
            Text(s.description, style: Theme.of(context).textTheme.bodyLarge),
            const Spacer(),
            ElevatedButton(
              onPressed: () {
                cart.addService(s);
                Get.toNamed(AppRoutes.cart);
              },
              child: Text('book_now'.tr),
            ),
          ],
        ),
      );
    });
  }
}
