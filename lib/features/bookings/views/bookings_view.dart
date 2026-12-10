import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/app_routes.dart';
import '../../../base/base_widget.dart';
import '../../../components/app_state_widgets.dart';
import '../../../components/empty_state_widget.dart';
import '../../../core/utils/app_dimens.dart';
import '../../../core/utils/date_time_utils.dart';
import '../controllers/bookings_controller.dart';

class BookingsView extends BaseView<BookingsController> {
  const BookingsView({super.key});

  @override
  String get title => 'bookings'.tr;

  @override
  Widget buildBody(BuildContext context) {
    final tabs = [
      'upcoming'.tr,
      'ongoing'.tr,
      'completed'.tr,
      'cancelled'.tr,
    ];

    return Column(
      children: [
        Obx(
          () => SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.all(AppDimens.padding12),
            child: Row(
              children: List.generate(tabs.length, (i) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(tabs[i]),
                    selected: controller.selectedTab.value == i,
                    onSelected: (_) => controller.changeTab(i),
                  ),
                );
              }),
            ),
          ),
        ),
        Expanded(
          child: Obx(() {
            if (controller.isLoading.value) return const AppLoadingState();
            if (controller.errorMessage.value != null &&
                controller.bookings.isEmpty) {
              return AppErrorState(
                message: controller.errorMessage.value!,
                onRetry: controller.fetchBookings,
              );
            }
            if (controller.bookings.isEmpty) {
              return EmptyStateWidget(title: 'no_bookings'.tr);
            }

            return ListView.separated(
              padding: EdgeInsets.all(AppDimens.padding16),
              itemCount: controller.bookings.length,
              separatorBuilder: (_, _) =>
                  SizedBox(height: AppDimens.spaceSmall),
              itemBuilder: (_, index) {
                final b = controller.bookings[index];
                return Card(
                  child: ListTile(
                    title: Text(
                      b.salonName.isNotEmpty ? b.salonName : '#${b.id}',
                    ),
                    subtitle: Text(
                      '${DateTimeUtils.formatDateTime(b.slotStart)} • ${b.status.apiValue}',
                    ),
                    trailing: Text(DateTimeUtils.formatCurrency(b.totalAmount)),
                    onTap: () => Get.toNamed(AppRoutes.tracking, arguments: b.id),
                  ),
                );
              },
            );
          }),
        ),
      ],
    );
  }
}
