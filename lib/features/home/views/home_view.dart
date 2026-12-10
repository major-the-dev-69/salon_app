import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/app_routes.dart';
import '../../../base/base_widget.dart';
import '../../../components/app_state_widgets.dart';
import '../../../core/config/app_enums.dart';
import '../../../core/utils/app_dimens.dart';
import '../../../core/utils/date_time_utils.dart';
import '../../../services/salon_context_service.dart';
import '../../cart/controllers/cart_controller.dart';
import '../controllers/home_controller.dart';

class HomeView extends BaseView<HomeController> {
  const HomeView({super.key});

  @override
  bool get showAppBar => false;

  @override
  Widget buildBody(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value &&
          controller.popularServices.isEmpty &&
          controller is SingleSalonHomeController) {
        return const AppLoadingState();
      }
      if (controller is MultiSalonHomeController) {
        return _buildMultiSalonHome(
          context,
          controller as MultiSalonHomeController,
        );
      }
      return _buildSingleSalonHome(
        context,
        controller as SingleSalonHomeController,
      );
    });
  }

  Widget _buildSingleSalonHome(
    BuildContext context,
    SingleSalonHomeController c,
  ) {
    final cart = Get.find<CartController>();
    return RefreshIndicator(
      onRefresh: c.loadHome,
      child: ListView(
        padding: EdgeInsets.all(AppDimens.padding16),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      c.salon.value?.name ?? 'app_name'.tr,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    if (c.salon.value?.address.isNotEmpty == true)
                      Text(
                        c.salon.value!.address,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => Get.toNamed(AppRoutes.cart),
                icon: const Icon(Icons.shopping_bag_outlined),
              ),
            ],
          ),
          SizedBox(height: AppDimens.spaceMedium),
          Row(
            children: [
              ChoiceChip(
                label: Text('women'.tr),
                selected: c.selectedGender.value == Gender.women,
                onSelected: (_) => c.setGender(Gender.women),
              ),
              SizedBox(width: AppDimens.spaceSmall),
              ChoiceChip(
                label: Text('men'.tr),
                selected: c.selectedGender.value == Gender.men,
                onSelected: (_) => c.setGender(Gender.men),
              ),
              const Spacer(),
              SegmentedButton<OrderType>(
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
                selected: {c.orderType.value},
                onSelectionChanged: (s) => c.setOrderType(s.first),
              ),
            ],
          ),
          if (c.activeBooking.value != null) ...[
            SizedBox(height: AppDimens.spaceMedium),
            Card(
              child: ListTile(
                title: Text('active_booking'.tr),
                subtitle: Text(c.activeBooking.value!.status.apiValue),
                trailing: TextButton(
                  onPressed: () => Get.toNamed(
                    AppRoutes.tracking,
                    arguments: c.activeBooking.value!.id,
                  ),
                  child: Text('track'.tr),
                ),
              ),
            ),
          ],
          SizedBox(height: AppDimens.spaceMedium),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'popular_services'.tr,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              TextButton(
                onPressed: () => Get.toNamed(AppRoutes.gallery),
                child: Text('hairstyle_gallery'.tr),
              ),
            ],
          ),
          ...c.popularServices.map(
            (service) => Card(
              child: ListTile(
                title: Text(service.name),
                subtitle: Text(
                  '${DateTimeUtils.formatDurationMinutes(service.durationMin)} • ${DateTimeUtils.formatCurrency(service.effectivePrice(c.orderType.value))}',
                ),
                trailing: TextButton(
                  onPressed: () => cart.addService(service),
                  child: Text('add_to_cart'.tr),
                ),
                onTap: () =>
                    Get.toNamed(AppRoutes.serviceDetail, arguments: service),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMultiSalonHome(
    BuildContext context,
    MultiSalonHomeController c,
  ) {
    return RefreshIndicator(
      onRefresh: c.loadHome,
      child: ListView(
        padding: EdgeInsets.all(AppDimens.padding16),
        children: [
          TextField(
            controller: c.searchController,
            decoration: InputDecoration(
              hintText: 'search_salons_hint'.tr,
              prefixIcon: const Icon(Icons.search),
            ),
            onSubmitted: (_) => c.loadHome(),
          ),
          SizedBox(height: AppDimens.spaceMedium),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'nearby_salons'.tr,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              TextButton(
                onPressed: () => Get.toNamed(AppRoutes.salonList),
                child: Text('salons'.tr),
              ),
            ],
          ),
          ...c.nearbySalons.map(
            (salon) => Card(
              child: ListTile(
                title: Text(salon.name),
                subtitle: Text(salon.address),
                trailing: Text('★ ${salon.rating.toStringAsFixed(1)}'),
                onTap: () {
                  Get.find<SalonContextService>().setSalon(salon);
                  Get.toNamed(AppRoutes.salonDetail, arguments: salon);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
