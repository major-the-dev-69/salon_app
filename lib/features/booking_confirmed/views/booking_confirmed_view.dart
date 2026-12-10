import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/app_routes.dart';
import '../../../base/base_widget.dart';
import '../../../core/style/color/app_color.dart';
import '../../../core/utils/app_dimens.dart';
import '../controllers/booking_confirmed_controller.dart';

class BookingConfirmedView extends BaseView<BookingConfirmedController> {
  const BookingConfirmedView({super.key});

  @override
  String get title => 'booking_confirmed'.tr;

  @override
  Widget buildBody(BuildContext context) {
    final booking = controller.booking.value;
    return Padding(
      padding: EdgeInsets.all(AppDimens.paddingLarge),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Icon(
            Icons.check_circle_rounded,
            size: 72,
            color: AppColor.success,
          ),
          SizedBox(height: AppDimens.spaceMedium),
          Text(
            'booking_confirmed'.tr,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          if (booking != null) ...[
            SizedBox(height: AppDimens.spaceSmall),
            Text(
              'ID: ${booking.id}',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
          SizedBox(height: AppDimens.spaceLarge),
          ElevatedButton(
            onPressed: () =>
                Get.offNamed(AppRoutes.tracking, arguments: booking?.id),
            child: Text('track_order'.tr),
          ),
          SizedBox(height: AppDimens.spaceSmall),
          OutlinedButton(
            onPressed: () => Get.offAllNamed(AppRoutes.main),
            child: Text('home'.tr),
          ),
        ],
      ),
    );
  }
}
