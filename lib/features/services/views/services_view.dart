import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../app/app_routes.dart';
import '../../../base/base_widget.dart';
import '../../../components/app_state_widgets.dart';
import '../../../components/empty_state_widget.dart';
import '../../../core/utils/app_assets.dart';
import '../../../core/utils/app_dimens.dart';
import '../../../core/utils/date_time_utils.dart';
import '../../cart/controllers/cart_controller.dart';
import '../controllers/services_controller.dart';

class ServicesView extends BaseView<ServicesController> {
  const ServicesView({super.key});

  @override
  bool get showAppBar => false;

  @override
  bool get useSafeArea => false;

  Color get _deepPrimary =>
      Color.lerp(colorScheme.primary, colorScheme.shadow, 0.45)!;

  @override
  Widget buildBody(BuildContext context) {
    final cart = Get.find<CartController>();
    final topPadding = MediaQuery.paddingOf(context).top;
    final isDark = theme.brightness == Brightness.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Obx(() {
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

        return Column(
          children: [
            Container(
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(
                16.dp,
                topPadding + 14.dp,
                16.dp,
                16.dp,
              ),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [colorScheme.primary, _deepPrimary],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      baseIcon(
                            AppAssets.scissorIcon,
                            size: 20.dp,
                            color: colorScheme.secondary,
                          ) ??
                          const SizedBox.shrink(),
                      SizedBox(width: 8.dp),
                      Text(
                        'services'.tr,
                        style: textTheme.headlineSmall?.copyWith(
                          fontSize: 21.sp,
                          fontWeight: FontWeight.w700,
                          color: colorScheme.onPrimary,
                        ),
                      ),
                      const Spacer(),
                      InkWell(
                        onTap: () => Get.toNamed(AppRoutes.cart),
                        borderRadius: BorderRadius.circular(8.dp),
                        child: Container(
                          padding: EdgeInsets.all(8.dp),
                          decoration: BoxDecoration(
                            color: _deepPrimary.withValues(alpha: 0.7),
                            borderRadius: BorderRadius.circular(8.dp),
                            border: Border.all(
                              color: colorScheme.secondary.withValues(
                                alpha: 0.35,
                              ),
                            ),
                          ),
                          child: baseIcon(
                            AppAssets.bagIcon,
                            size: 18.dp,
                            color: colorScheme.secondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (controller.categories.isNotEmpty) ...[
                    SizedBox(height: 14.dp),
                    SizedBox(
                      height: 40.dp,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: controller.categories.length,
                        separatorBuilder: (_, _) => SizedBox(width: 8.dp),
                        itemBuilder: (_, index) {
                          final c = controller.categories[index];
                          final selected =
                              controller.selectedCategoryId.value == c.id;
                          return InkWell(
                            onTap: () {
                              controller.selectedCategoryId.value = selected
                                  ? ''
                                  : c.id;
                            },
                            borderRadius: BorderRadius.circular(8.dp),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              padding: EdgeInsets.symmetric(
                                horizontal: 10.dp,
                                vertical: 6.dp,
                              ),
                              decoration: BoxDecoration(
                                color: selected
                                    ? colorScheme.secondary
                                    : _deepPrimary.withValues(alpha: 0.65),
                                borderRadius: BorderRadius.circular(8.dp),
                                border: Border.all(
                                  color: selected
                                      ? colorScheme.secondary
                                      : colorScheme.secondary.withValues(
                                          alpha: 0.3,
                                        ),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  baseImage(
                                    c.icon ?? '',
                                    width: 22.dp,
                                    height: 22.dp,
                                    radius: 4.dp,
                                  ),
                                  SizedBox(width: 6.dp),
                                  Text(
                                    c.name,
                                    style: textTheme.bodySmall?.copyWith(
                                      fontSize: 12.sp,
                                      fontWeight: FontWeight.w600,
                                      color: selected
                                          ? colorScheme.onSecondary
                                          : colorScheme.onPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Expanded(
              child: items.isEmpty
                  ? EmptyStateWidget(title: 'no_services'.tr)
                  : RefreshIndicator(
                      color: colorScheme.secondary,
                      onRefresh: controller.fetchCatalog,
                      child: ListView.separated(
                        padding: EdgeInsets.all(16.dp),
                        itemCount: items.length,
                        separatorBuilder: (_, _) => SizedBox(height: 12.dp),
                        itemBuilder: (_, index) {
                          final service = items[index];
                          final imageUrl = service.images.isNotEmpty
                              ? service.images.first
                              : '';
                          final borderColor = isDark
                              ? colorScheme.secondary.withValues(alpha: 0.18)
                              : colorScheme.outlineVariant.withValues(
                                  alpha: 0.7,
                                );

                          return InkWell(
                            onTap: () => Get.toNamed(
                              AppRoutes.serviceDetail,
                              arguments: service,
                            ),
                            borderRadius: BorderRadius.circular(8.dp),
                            child: Container(
                              padding: EdgeInsets.all(10.dp),
                              decoration: BoxDecoration(
                                color: theme.cardColor,
                                borderRadius: BorderRadius.circular(8.dp),
                                border: Border.all(color: borderColor),
                                boxShadow: [
                                  BoxShadow(
                                    color: colorScheme.shadow.withValues(
                                      alpha: isDark ? 0.25 : 0.05,
                                    ),
                                    blurRadius: 12.dp,
                                    offset: Offset(0, 4.dp),
                                  ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  baseImage(
                                    imageUrl,
                                    width: 90.dp,
                                    height: 90.dp,
                                    radius: 6.dp,
                                  ),
                                  SizedBox(width: 12.dp),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          service.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: textTheme.titleMedium
                                              ?.copyWith(
                                                fontSize: 15.sp,
                                                fontWeight: FontWeight.w700,
                                              ),
                                        ),
                                        if (service.description.isNotEmpty) ...[
                                          SizedBox(height: 3.dp),
                                          Text(
                                            service.description,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: textTheme.bodySmall
                                                ?.copyWith(fontSize: 11.5.sp),
                                          ),
                                        ],
                                        SizedBox(height: 8.dp),
                                        Row(
                                          children: [
                                            baseIcon(
                                                  AppAssets.clockIcon,
                                                  size: 13.dp,
                                                  color: colorScheme.primary,
                                                ) ??
                                                const SizedBox.shrink(),
                                            SizedBox(width: 4.dp),
                                            Text(
                                              DateTimeUtils.formatDurationMinutes(
                                                service.durationMin,
                                              ),
                                              style: textTheme.bodySmall
                                                  ?.copyWith(fontSize: 11.sp),
                                            ),
                                            const Spacer(),
                                            Text(
                                              DateTimeUtils.formatCurrency(
                                                service.effectivePrice(
                                                  controller.orderType.value,
                                                ),
                                              ),
                                              style: textTheme.titleMedium
                                                  ?.copyWith(
                                                    fontSize: 14.5.sp,
                                                    fontWeight: FontWeight.w700,
                                                    color: colorScheme.primary,
                                                  ),
                                            ),
                                            SizedBox(width: 8.dp),
                                            InkWell(
                                              onTap: () =>
                                                  cart.addService(service),
                                              borderRadius:
                                                  BorderRadius.circular(6.dp),
                                              child: Container(
                                                padding: EdgeInsets.symmetric(
                                                  horizontal: 10.dp,
                                                  vertical: 6.dp,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: colorScheme.primary,
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                        6.dp,
                                                      ),
                                                ),
                                                child: Text(
                                                  'add_to_cart'.tr,
                                                  style: textTheme.bodySmall
                                                      ?.copyWith(
                                                        fontSize: 11.sp,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        color: colorScheme
                                                            .onPrimary,
                                                      ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
            ),
            if (cart.items.isNotEmpty)
              SafeArea(
                top: false,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(16.dp, 8.dp, 16.dp, 12.dp),
                  child: baseButton(
                    '${'view_cart'.tr} (${cart.totalCount}) • ${DateTimeUtils.formatCurrency(cart.total.value)}',
                    onTap: () => Get.toNamed(AppRoutes.cart),
                    borderRadius: 8.dp,
                    icon: baseIcon(
                      AppAssets.bagIcon,
                      size: 18.dp,
                      color: colorScheme.onPrimary,
                    ),
                  ),
                ),
              ),
          ],
        );
      }),
    );
  }
}
