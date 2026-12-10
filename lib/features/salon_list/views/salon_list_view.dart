import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../base/base_widget.dart';
import '../../../components/app_map_view.dart';
import '../../../components/app_state_widgets.dart';
import '../../../components/empty_state_widget.dart';
import '../../../core/utils/app_dimens.dart';
import '../controllers/salon_list_controller.dart';

class SalonListView extends BaseView<SalonListController> {
  const SalonListView({super.key});

  @override
  String get title => 'salons'.tr;

  @override
  List<Widget> get actions => [
        Obx(
          () => IconButton(
            onPressed: () =>
                controller.isMapView.value = !controller.isMapView.value,
            icon: Icon(
              controller.isMapView.value ? Icons.list : Icons.map_outlined,
            ),
          ),
        ),
      ];

  @override
  Widget buildBody(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value) return const AppLoadingState();
      if (controller.errorMessage.value != null && controller.salons.isEmpty) {
        return AppErrorState(
          message: controller.errorMessage.value!,
          onRetry: controller.fetchSalons,
        );
      }
      if (controller.salons.isEmpty) {
        return EmptyStateWidget(title: 'no_services'.tr);
      }

      if (controller.isMapView.value) {
        return Padding(
          padding: EdgeInsets.all(AppDimens.padding16),
          child: AppMapView(
            label: 'nearby_salons'.tr,
            height: double.infinity,
          ),
        );
      }

      return ListView.separated(
        padding: EdgeInsets.all(AppDimens.padding16),
        itemCount: controller.salons.length,
        separatorBuilder: (_, _) => SizedBox(height: AppDimens.spaceSmall),
        itemBuilder: (_, index) {
          final salon = controller.salons[index];
          return Card(
            child: ListTile(
              title: Text(salon.name),
              subtitle: Text(salon.address),
              trailing: Text('★ ${salon.rating.toStringAsFixed(1)}'),
              onTap: () => controller.openSalon(salon),
            ),
          );
        },
      );
    });
  }
}
