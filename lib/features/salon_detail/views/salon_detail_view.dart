import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../base/base_widget.dart';
import '../../../components/app_map_view.dart';
import '../../../components/app_state_widgets.dart';
import '../../../core/utils/app_dimens.dart';
import '../../../core/utils/date_time_utils.dart';
import '../controllers/salon_detail_controller.dart';

class SalonDetailView extends BaseView<SalonDetailController> {
  const SalonDetailView({super.key});

  @override
  String get title => controller.salon.value?.name ?? 'salons'.tr;

  @override
  Widget buildBody(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value && controller.salon.value == null) {
        return const AppLoadingState();
      }
      final s = controller.salon.value;
      if (s == null) {
        return AppErrorState(
          message: controller.errorMessage.value ?? 'something_wrong'.tr,
        );
      }

      return ListView(
        padding: EdgeInsets.all(AppDimens.padding16),
        children: [
          Text(s.name, style: Theme.of(context).textTheme.headlineSmall),
          SizedBox(height: AppDimens.spaceXSmall),
          Text('${s.address} • ★ ${s.rating.toStringAsFixed(1)}'),
          SizedBox(height: AppDimens.spaceMedium),
          AppMapView(lat: s.lat, lng: s.lng, label: s.address, height: 150),
          SizedBox(height: AppDimens.spaceMedium),
          Text('services'.tr, style: Theme.of(context).textTheme.titleLarge),
          SizedBox(height: AppDimens.spaceSmall),
          ...controller.services.map(
            (svc) => Card(
              child: ListTile(
                title: Text(svc.name),
                subtitle: Text(
                  DateTimeUtils.formatDurationMinutes(svc.durationMin),
                ),
                trailing: Text(DateTimeUtils.formatCurrency(svc.price)),
              ),
            ),
          ),
          SizedBox(height: AppDimens.spaceLarge),
          ElevatedButton(
            onPressed: controller.openServices,
            child: Text('book_now'.tr),
          ),
        ],
      );
    });
  }
}
