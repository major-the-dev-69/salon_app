import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/app_routes.dart';
import '../../../base/base_widget.dart';
import '../../../components/app_map_view.dart';
import '../../../components/app_state_widgets.dart';
import '../../../core/utils/app_dimens.dart';
import '../controllers/live_tracking_controller.dart';

class LiveTrackingView extends BaseView<LiveTrackingController> {
  const LiveTrackingView({super.key});

  @override
  String get title => 'live_tracking'.tr;

  @override
  Widget buildBody(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value && controller.booking.value == null) {
        return const AppLoadingState();
      }
      final b = controller.booking.value;
      return ListView(
        padding: EdgeInsets.all(AppDimens.padding16),
        children: [
          AppMapView(
            lat: b?.worker?.lat,
            lng: b?.worker?.lng,
            label: b?.worker?.name ?? 'live_tracking'.tr,
            height: 240,
          ),
          SizedBox(height: AppDimens.spaceMedium),
          if (b != null)
            Card(
              child: ListTile(
                title: Text(b.worker?.name ?? 'select_professional'.tr),
                subtitle: Text('Status: ${b.status.apiValue}'),
                trailing: IconButton(
                  icon: const Icon(Icons.call),
                  onPressed: () {},
                ),
              ),
            ),
          SizedBox(height: AppDimens.spaceMedium),
          ElevatedButton(
            onPressed: () => Get.toNamed(
              AppRoutes.arrivalVerify,
              arguments: controller.bookingId,
            ),
            child: Text('scan_start_qr'.tr),
          ),
        ],
      );
    });
  }
}
