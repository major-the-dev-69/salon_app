import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/app_routes.dart';
import '../../../base/base_widget.dart';
import '../../../components/app_state_widgets.dart';
import '../../../components/empty_state_widget.dart';
import '../../../core/utils/app_dimens.dart';
import '../../../core/utils/date_time_utils.dart';
import '../../cart/controllers/cart_controller.dart';
import '../controllers/services_controller.dart';

class ServicesView extends BaseView<ServicesController> {
  const ServicesView({super.key});

  @override
  String get title => 'services'.tr;

  @override
  Widget buildBody(BuildContext context) {
    final cart = Get.find<CartController>();

    return Obx(() {
      if (controller.isLoading.value && controller.services.isEmpty) {
        return const AppLoadingState();
      }
      if (controller.errorMessage.value != null &&
          controller.services.isEmpty) {
        return AppErrorState(
          message: controller.errorMessage.value!,
          onRetry: controller.fetchCatalog,
        );
      }

      final items = controller.filteredServices;
      if (items.isEmpty) {
        return EmptyStateWidget(title: 'no_services'.tr);
      }

      return Column(
        children: [
          if (controller.categories.isNotEmpty)
            SizedBox(
              height: 48,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(horizontal: AppDimens.padding16),
                children: controller.categories.map((c) {
                  final selected =
                      controller.selectedCategoryId.value == c.id;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(c.name),
                      selected: selected,
                      onSelected: (_) {
                        controller.selectedCategoryId.value =
                            selected ? '' : c.id;
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
          Expanded(
            child: ListView.separated(
              padding: EdgeInsets.all(AppDimens.padding16),
              itemCount: items.length,
              separatorBuilder: (_, _) =>
                  SizedBox(height: AppDimens.spaceSmall),
              itemBuilder: (_, index) {
                final service = items[index];
                return Card(
                  child: ListTile(
                    title: Text(service.name),
                    subtitle: Text(
                      '${DateTimeUtils.formatDurationMinutes(service.durationMin)} • ${DateTimeUtils.formatCurrency(service.effectivePrice(controller.orderType.value))}',
                    ),
                    trailing: TextButton(
                      onPressed: () => cart.addService(service),
                      child: Text('add_to_cart'.tr),
                    ),
                    onTap: () =>
                        Get.toNamed(AppRoutes.serviceDetail, arguments: service),
                  ),
                );
              },
            ),
          ),
          if (cart.items.isNotEmpty)
            SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.all(AppDimens.padding16),
                child: ElevatedButton(
                  onPressed: () => Get.toNamed(AppRoutes.cart),
                  child: Text(
                    '${'view_cart'.tr} (${cart.totalCount}) • ${DateTimeUtils.formatCurrency(cart.total.value)}',
                  ),
                ),
              ),
            ),
        ],
      );
    });
  }
}
