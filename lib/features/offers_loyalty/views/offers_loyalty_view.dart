import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../base/base_widget.dart';
import '../../../components/app_state_widgets.dart';
import '../../../components/empty_state_widget.dart';
import '../../../core/utils/app_dimens.dart';
import '../controllers/offers_loyalty_controller.dart';

class OffersLoyaltyView extends BaseView<OffersLoyaltyController> {
  const OffersLoyaltyView({super.key});

  @override
  String get title => 'offers_loyalty'.tr;

  @override
  Widget buildBody(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value && controller.offers.isEmpty) {
        return const AppLoadingState();
      }
      if (controller.errorMessage.value != null && controller.offers.isEmpty) {
        return AppErrorState(
          message: controller.errorMessage.value!,
          onRetry: controller.fetchOffersAndLoyalty,
        );
      }

      return ListView(
        padding: EdgeInsets.all(AppDimens.padding16),
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.stars_rounded),
              title: Text('loyalty_points'.tr),
              trailing: Text(
                '${controller.loyaltyPoints.value}',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
          ),
          SizedBox(height: AppDimens.spaceMedium),
          if (controller.offers.isEmpty)
            EmptyStateWidget(title: 'no_offers'.tr)
          else
            ...controller.offers.map(
              (o) => Card(
                child: ListTile(
                  title: Text(o.title),
                  subtitle: Text(o.description),
                  trailing: Chip(label: Text(o.code)),
                ),
              ),
            ),
        ],
      );
    });
  }
}
